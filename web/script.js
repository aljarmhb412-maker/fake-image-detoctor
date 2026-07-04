// عناصر DOM
const uploadArea = document.getElementById('uploadArea');
const imageInput = document.getElementById('imageInput');
const selectBtn = document.getElementById('selectBtn');
const imagePreview = document.getElementById('imagePreview');
const previewImage = document.getElementById('previewImage');
const imageName = document.getElementById('imageName');
const imageSize = document.getElementById('imageSize');
const imageDimensions = document.getElementById('imageDimensions');
const changeImageBtn = document.getElementById('changeImageBtn');
const analyzeBtn = document.getElementById('analyzeBtn');
const resultSection = document.getElementById('resultSection');
const resultCard = document.getElementById('resultCard');
const resultIcon = document.getElementById('resultIcon');
const resultTitle = document.getElementById('resultTitle');
const resultDescription = document.getElementById('resultDescription');
const progressBar = document.getElementById('progressBar');
const confidenceContainer = document.getElementById('confidenceContainer');
const confidenceValue = document.getElementById('confidenceValue');
const detailsContainer = document.getElementById('detailsContainer');
const detailsBtn = document.getElementById('detailsBtn');
const technicalDetails = document.getElementById('technicalDetails');
const detailsList = document.getElementById('detailsList');

// عناوين الخادم المحتملة
const API_URLS = [
    'http://localhost:5000',
    'http://127.0.0.1:5000', 
    'http://192.168.1.32:5000'
];

let API_URL = 'http://localhost:5000';

// أحداث سحب وإفلات الملفات
uploadArea.addEventListener('dragover', (e) => {
    e.preventDefault();
    uploadArea.classList.add('dragover');
});

uploadArea.addEventListener('dragleave', () => {
    uploadArea.classList.remove('dragover');
});

uploadArea.addEventListener('drop', (e) => {
    e.preventDefault();
    uploadArea.classList.remove('dragover');
    
    const files = e.dataTransfer.files;
    if (files.length > 0 && files[0].type.startsWith('image/')) {
        handleImageFile(files[0]);
    } else {
        showError('Please select a valid image file.');
    }
});

// أحداث اختيار الملف
selectBtn.addEventListener('click', () => {
    imageInput.click();
});

imageInput.addEventListener('change', (e) => {
    if (e.target.files.length > 0) {
        handleImageFile(e.target.files[0]);
    }
});

changeImageBtn.addEventListener('click', () => {
    imagePreview.style.display = 'none';
    uploadArea.style.display = 'block';
    resultSection.style.display = 'none';
    technicalDetails.style.display = 'none';
    detailsBtn.textContent = 'Show Technical Details';
});

// تفاصيل التقنية
detailsBtn.addEventListener('click', () => {
    if (technicalDetails.style.display === 'none') {
        technicalDetails.style.display = 'block';
        detailsBtn.textContent = 'Hide Technical Details';
    } else {
        technicalDetails.style.display = 'none';
        detailsBtn.textContent = 'Show Technical Details';
    }
});

// معالجة ملف الصورة
function handleImageFile(file) {
    // التحقق من نوع الملف
    if (!file.type.startsWith('image/')) {
        showError('Please select a valid image file.');
        return;
    }
    
    // التحقق من حجم الملف (10MB كحد أقصى)
    const maxSize = 10 * 1024 * 1024; // 10MB
    if (file.size > maxSize) {
        showError('The image size is too large. The maximum allowed is 10MB.');
        return;
    }
    
    // عرض معلومات الصورة
    imageName.textContent = file.name;
    imageSize.textContent = formatFileSize(file.size);
    
    // إنشاء رابط لعرض الصورة
    const imageURL = URL.createObjectURL(file);
    previewImage.src = imageURL;
    
    // الحصول على أبعاد الصورة بعد تحميلها
    previewImage.onload = function() {
        imageDimensions.textContent = `Dimensions: ${this.width} × ${this.height} px`;
    };
    
    // إظهار معاينة الصورة وإخفاء منطقة الرفع
    uploadArea.style.display = 'none';
    imagePreview.style.display = 'block';
    resultSection.style.display = 'none';
    technicalDetails.style.display = 'none';
    detailsBtn.textContent = 'Show Technical Details';
}

// تحليل الصورة
analyzeBtn.addEventListener('click', async () => {
    const file = imageInput.files[0];
    if (!file) {
        showError('Please select an image first.');
        return;
    }
    
    // إظهار قسم النتائج وإعداد واجهة التحليل
    resultSection.style.display = 'block';
    resultCard.className = 'result-card';
    resultIcon.innerHTML = '<i class="fas fa-spinner fa-spin"></i>';
    resultTitle.textContent = 'Analyzing...';
    resultDescription.textContent = 'Please wait while the image is being analyzed';
    confidenceContainer.style.display = 'none';
    detailsContainer.style.display = 'none';
    technicalDetails.style.display = 'none';
    detailsBtn.textContent = 'Show Technical Details';
    
    try {
        // إرسال الصورة للخادم
        const formData = new FormData();
        formData.append('image', file);
        
        // محاكاة التقدم
        let progress = 0;
        const progressInterval = setInterval(() => {
            progress += Math.random() * 15;
            if (progress > 90) {
                progress = 90;
                clearInterval(progressInterval);
            }
            progressBar.style.width = `${progress}%`;
        }, 300);
        
        // محاولة الاتصال بجميع العناوين
        let response = null;
        let lastError = null;
        
        for (const url of API_URLS) {
            try {
                console.log(`🔄 Attempting to connect to the server: ${url}`);
                response = await fetch(`${url}/analyze`, {
                    method: 'POST',
                    body: formData
                });
                
                if (response.ok) {
                    API_URL = url;
                    console.log(`✅ Successfully connected to the server: ${url}`);
                    break;
                }
            } catch (error) {
                lastError = error;
                console.log(`❌Failed to connect to the server:  ${url}`, error.message);
                continue;
            }
        }
        
        if (!response || !response.ok) {
            throw new Error(lastError?.message || `Failed to analyze the image: ${response?.status}`);
        }
        
        const result = await response.json();
        
        // إكمال شريط التقدم
        clearInterval(progressInterval);
        progressBar.style.width = '100%';
        
        // عرض النتيجة
        displayResult(result);
        
    } catch (error) {
        console.error('Error:', error);
        resultIcon.innerHTML = '<i class="fas fa-exclamation-triangle"></i>';
        resultTitle.textContent = 'Analysis Error';
        resultDescription.textContent = 'An error occurred while analyzing the image. Make sure the backend server is running.';
        
        // إظهار تفاصيل الخطأ للمستخدم
        confidenceContainer.style.display = 'block';
        confidenceValue.textContent = '0%';
        detailsContainer.style.display = 'block';
        detailsList.innerHTML = `
            <li>${error.message}</li>
            <li>Make sure the server is running with: python app.py</li>
            <li>Open the browser at: http://localhost:8000</li>
        `;
    }
});

// عرض نتيجة التحليل
function displayResult(result) {
    // التحقق من وجود خطأ في النتيجة
    if (result.error) {
        resultIcon.innerHTML = '<i class="fas fa-exclamation-triangle"></i>';
        resultTitle.textContent = 'Analysis Error';
        resultDescription.textContent = result.error;
        confidenceContainer.style.display = 'block';
        confidenceValue.textContent = '0%';
        return;
    }
    
    const isReal = result.prediction === 'real';
    const confidence = (result.confidence * 100).toFixed(2);
    const modelUsed = result.model_used || 'real';
    
    if (isReal) {
        resultCard.classList.add('result-real');
        resultIcon.innerHTML = '<i class="fas fa-check-circle"></i>';
        resultTitle.textContent = 'Fake Image';
        resultDescription.textContent = 'Evidence indicates that the image was altered using AI.';
    } else {
        resultCard.classList.add('result-fake');
        resultIcon.innerHTML = '<i class="fas fa-exclamation-triangle"></i>';
        resultTitle.textContent = 'Real Image';
        resultDescription.textContent = 'The image was analyzed and no signs of manipulation were found.';
    }
    
    confidenceContainer.style.display = 'block';
    detailsContainer.style.display = 'block';
    confidenceValue.textContent = `${confidence}%`;
    
    // إضافة التفاصيل التقنية
    detailsList.innerHTML = '';
    const details = [
        `Analysis Model: ${modelUsed === 'real' ? 'Advanced CNN' : 'Experimental Model'}`,
        `Confidence Level: ${confidence}%`,
        `Raw Result: ${(result.raw_score * 100).toFixed(2)}%`,
        `Analysis Method: ${modelUsed === 'real' ? 'AI-powered analysis' : 'Experimental analysis'}`,
        `Status: ${modelUsed === 'real' ? 'Real Model' : 'Experimental Mode'}`
    ];

    if (result.image_info) {
        details.push(`Image Dimensions: ${result.image_info.width} × ${result.image_info.height}`);
        details.push(`File Size: ${formatFileSize(result.image_info.file_size)}`);
    }

    // إضافة معلومات إضافية بناءً على النتيجة
    if (isReal) {
        details.push('Recommendation: The image is reliable for use.');
    } else {
        details.push('Recommendation: Use caution when using this image.');
    }
    
    details.forEach(detail => {
        const li = document.createElement('li');
        li.textContent = detail;
        detailsList.appendChild(li);
    });
}

// تنسيق حجم الملف
function formatFileSize(bytes) {
    if (bytes === 0) return '0 Bytes';
    
    const k = 1024;
    const sizes = ['Bytes', 'KB', 'MB', 'GB'];
    const i = Math.floor(Math.log(bytes) / Math.log(k));
    
    return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
}

// دالة لعرض الأخطاء
function showError(message) {
    alert(message);
}

// دالة للتحقق من أن الخادم يعمل
async function checkServerHealth() {
    for (const url of API_URLS) {
        try {
            const response = await fetch(`${url}/health`);
            if (response.ok) {
                const data = await response.json();
                console.log(`✅ Server is healthy: ${url}`, data);
                showNotification(`✅ Server Connected: ${url}`, 'success');
                return url;
            }
        } catch (error) {
            console.warn(`❌ Server unavailable: ${url}`, error.message);
        }
    }
    
    showNotification('❌ Server is not connected. Make sure the backend is running.', 'error');
    return null;
}

// دالة لعرض الإشعارات
function showNotification(message, type = 'info') {
    const notification = document.createElement('div');
    const bgColor = type === 'success' ? '#48bb78' : type === 'error' ? '#f56565' : '#4299e1';
    
    notification.style.cssText = `
        position: fixed;
        top: 20px;
        right: 20px;
        background: ${bgColor};
        color: white;
        padding: 15px 20px;
        border-radius: 8px;
        z-index: 10000;
        max-width: 400px;
        box-shadow: 0 4px 12px rgba(0,0,0,0.15);
        font-family: 'Tajawal', sans-serif;
    `;
    
    notification.innerHTML = message;
    document.body.appendChild(notification);
    
    // إخفاء الرسالة بعد 5 ثوان
    setTimeout(() => {
        notification.remove();
    }, 5000);
}

// تهيئة التطبيق
document.addEventListener('DOMContentLoaded', async () => {
    console.log('🚀 Fake Image Detector app loaded');
    
    // التحقق من صحة الخادم بعد تحميل الصفحة
    setTimeout(async () => {
        const workingServer = await checkServerHealth();
        if (workingServer) {
            API_URL = workingServer;
        }
    }, 1000);
});

console.log('✅ script.js loaded successfully');
