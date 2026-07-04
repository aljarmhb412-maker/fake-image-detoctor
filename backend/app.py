from flask import Flask, request, jsonify
from flask_cors import CORS
import os
from werkzeug.utils import secure_filename
import tensorflow as tf
import cv2
import numpy as np
import logging

# إعداد التسجيل لعرض المعلومات في الكونسول
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = Flask(__name__)

# إعداد CORS للسماح بالطلبات من المصادر المحددة
CORS(app, resources={
    r"/*": {
        "origins": ["http://localhost:3000", "http://127.0.0.1:3000", "file://"],
        "methods": ["GET", "POST"],
        "allow_headers": ["Content-Type"]
    }
})

# إعدادات التطبيق
app.config['UPLOAD_FOLDER'] = 'uploads'  # مجلد حفظ الصور المرفوعة
app.config['MAX_CONTENT_LENGTH'] = 10 * 1024 * 1024  # الحد الأقصى لحجم الصورة 10MB
ALLOWED_EXTENSIONS = {'png', 'jpg', 'jpeg', 'bmp', 'tiff'}  # الصيغ المسموح بها

# إنشاء مجلد التحميلات إذا لم يكن موجوداً
os.makedirs(app.config['UPLOAD_FOLDER'], exist_ok=True)

# المتغير العالمي للنموذج
model = None

# دالة لتحميل النموذج
def load_model():
    global model
    try:
        model_path = '../model/cnn_model1.h5'
        if os.path.exists(model_path):
            model = tf.keras.models.load_model(model_path)
            logger.info(f"Model loaded successfully from: {model_path}")
        else:
            logger.warning("Model file not found. Using dummy model.")
    except Exception as e:
        logger.error(f"Error loading model: {e}")

# دالة لمعالجة الصورة لتناسب النموذج
def preprocess_image(image, target_size=(128, 128)):
    try:
        # تغيير حجم الصورة
        resized_image = cv2.resize(image, target_size)
        
        # تحويل BGR إلى RGB إذا كانت الصورة ملونة
        if len(resized_image.shape) == 3:
            resized_image = cv2.cvtColor(resized_image, cv2.COLOR_BGR2RGB)
        
        # تطبيع القيم بين 0 و1
        normalized_image = resized_image.astype(np.float32) / 255.0
        
        return normalized_image
    except Exception as e:
        logger.error(f"Error preprocessing image: {e}")
        raise

# دالة للتحقق من صيغة الملف المرفوع
def allowed_file(filename):
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS

# دالة لتحليل الصورة باستخدام النموذج الحقيقي
def analyze_image_with_model(image_path):
    try:
        # قراءة الصورة من المسار
        image = cv2.imread(image_path)
        if image is None:
            return {'error': 'Failed to load image'}
        
        # معالجة الصورة
        processed_image = preprocess_image(image)
        
        # إضافة بُعد الدُفعة لتناسب النموذج
        processed_image = np.expand_dims(processed_image, axis=0)
        
        # التنبؤ باستخدام النموذج
        prediction = model.predict(processed_image, verbose=0)
        
        # تفسير النتيجة
        confidence = float(prediction[0][0])
        
        # تحديد النتيجة بناءً على عتبة 0.5
        result = 'real' if confidence > 0.5 else 'fake'
        final_confidence = confidence if result == 'real' else 1 - confidence
        
        logger.info(f"Image analysis: {result} with confidence {final_confidence:.2f}")
        
        return {
            'prediction': result,
            'confidence': float(final_confidence),
            'raw_score': float(confidence),
            'model_used': 'real',
            'status': 'success'
        }
        
    except Exception as e:
        logger.error(f"Error analyzing image: {e}")
        return {'error': f'Error analyzing image: {str(e)}', 'status': 'error'}

# إضافة رؤوس CORS بعد كل طلب
@app.after_request
def after_request(response):
    response.headers.add('Access-Control-Allow-Origin', '*')
    response.headers.add('Access-Control-Allow-Headers', 'Content-Type,Authorization')
    response.headers.add('Access-Control-Allow-Methods', 'GET,PUT,POST,DELETE,OPTIONS')
    return response

# صفحة رئيسية تعرض حالة الخادم
@app.route('/', methods=['GET'])
def home():
    return jsonify({
        'message': 'Welcome to Fake Image Detector Server',
        'status': 'running',
        'model_loaded': model is not None,
        'endpoints': {
            'analyze_image': '/analyze (POST)',
            'server_health': '/health (GET)'
        }
    })

# التحقق من صحة الخادم
@app.route('/health', methods=['GET'])
def health_check():
    return jsonify({
        'status': 'running',
        'model_loaded': model is not None,
        'timestamp': str(np.datetime64('now'))
    })

# نقطة النهاية لتحليل الصورة
@app.route('/analyze', methods=['POST', 'OPTIONS'])
def analyze():
    if request.method == 'OPTIONS':
        return jsonify({'status': 'ok'}), 200
        
    try:
        # التحقق من وجود ملف صورة
        if 'image' not in request.files:
            return jsonify({'error': 'No image file provided', 'status': 'error'}), 400
        
        file = request.files['image']
        
        # التحقق من اختيار ملف
        if file.filename == '':
            return jsonify({'error': 'No file selected', 'status': 'error'}), 400
        
        # التحقق من صحة الملف
        if file and allowed_file(file.filename):
            filename = secure_filename(file.filename)
            filepath = os.path.join(app.config['UPLOAD_FOLDER'], filename)
            file.save(filepath)
            
            logger.info(f"Received image: {filename}")
            
            # تحليل الصورة
            if model is not None:
                result = analyze_image_with_model(filepath)
            else:
                result = {'error': 'Model not loaded', 'status': 'error'}
            
            # حذف الملف بعد التحليل
            try:
                os.remove(filepath)
            except:
                pass
            
            if 'error' in result:
                return jsonify(result), 500
            
            return jsonify(result)
        else:
            return jsonify({'error': 'File type not allowed', 'status': 'error'}), 400
            
    except Exception as e:
        logger.error(f"Request processing error: {e}")
        return jsonify({'error': f'Server error: {str(e)}', 'status': 'error'}), 500

# التحقق من حالة النموذج
@app.route('/model-status', methods=['GET'])
def model_status():
    return jsonify({
        'model_loaded': model is not None,
        'model_type': 'real' if model is not None else 'none'
    })

# تشغيل الخادم
if __name__ == '__main__':
    logger.info("Starting Fake Image Detector Server...")
    load_model()
    
    logger.info("=" * 50)
    logger.info("Fake Image Detector Server is ready!")
    logger.info(f"Model loaded: {model is not None}")
    logger.info("=" * 50)
    
    app.run(debug=True, host='0.0.0.0', port=5000, threaded=True)
