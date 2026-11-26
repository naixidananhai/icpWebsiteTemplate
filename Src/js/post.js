// 等待DOM加载完成
document.addEventListener('DOMContentLoaded', function() {
    // 获取表单和相关元素
    const infoTypeSelect = document.getElementById('info-type');
    const jobFields = document.getElementById('job-fields');
    const secondHandFields = document.getElementById('second-hand-fields');
    const postForm = document.getElementById('post-info-form');
    
    // 监听信息类型变化
    if (infoTypeSelect) {
        infoTypeSelect.addEventListener('change', function() {
            // 根据选择的信息类型显示相应的字段
            const selectedType = this.value;
            
            if (selectedType === 'job') {
                jobFields.style.display = 'block';
                secondHandFields.style.display = 'none';
            } else if (selectedType === 'second-hand') {
                jobFields.style.display = 'none';
                secondHandFields.style.display = 'block';
            } else {
                jobFields.style.display = 'none';
                secondHandFields.style.display = 'none';
            }
        });
    }
    
    // 监听表单提交
    if (postForm) {
        postForm.addEventListener('submit', function(event) {
            // 阻止表单默认提交
            event.preventDefault();
            
            // 收集表单数据
            const formData = collectFormData(this);
            
            // 验证表单数据
            const validationResult = validateFormData(formData);
            
            if (validationResult.isValid) {
                // 在实际应用中，这里会发送数据到服务器
                // 这里只是模拟提交成功
                const posts = JSON.parse(localStorage.getItem('zlhtPosts') || '[]');
                posts.unshift({
                    id: `P${Date.now()}`,
                    title: formData.title,
                    type: formData.infoType === 'job' ? '企业咨询' : '通讯设备销售',
                    status: '待平台审核',
                    createdAt: new Date().toLocaleString('zh-CN')
                });
                localStorage.setItem('zlhtPosts', JSON.stringify(posts.slice(0, 20)));
                
                // 显示成功消息
                showSuccessMessage();
                
                // 重置表单
                this.reset();
                jobFields.style.display = 'none';
                secondHandFields.style.display = 'none';
                
                console.log('提交的表单数据:', formData);
            } else {
                // 显示验证错误
                alert('请填写必填字段: ' + validationResult.missingFields.join(', '));
            }
        });
    }
});

// 收集表单数据
function collectFormData(form) {
    const formData = {};
    
    // 通用字段
    formData.infoType = document.getElementById('info-type').value;
    formData.title = document.getElementById('title').value;
    formData.description = document.getElementById('description').value;
    formData.publisherName = document.getElementById('publisher-name').value;
    formData.publisherPhone = document.getElementById('publisher-phone').value;
    
    // 处理文件上传（这里只是模拟，实际应用需要更复杂的处理）
    const fileInput = document.getElementById('images');
    formData.hasImages = fileInput.files.length > 0;
    formData.imageCount = fileInput.files.length;
    
    // 根据信息类型添加特定字段
    if (formData.infoType === 'job') {
        formData.company = document.getElementById('company').value;
        formData.salary = document.getElementById('salary').value;
        formData.location = document.getElementById('location').value;
        formData.requirements = document.getElementById('requirements').value;
    } else if (formData.infoType === 'second-hand') {
        formData.price = document.getElementById('price').value;
        formData.condition = document.getElementById('condition').value;
        formData.itemLocation = document.getElementById('item-location').value;
    }
    
    return formData;
}

// 验证表单数据
function validateFormData(formData) {
    const result = {
        isValid: true,
        missingFields: []
    };
    
    // 验证通用字段
    if (!formData.infoType) {
        result.isValid = false;
        result.missingFields.push('信息类型');
    }
    
    if (!formData.title) {
        result.isValid = false;
        result.missingFields.push('标题');
    }
    
    if (!formData.description) {
        result.isValid = false;
        result.missingFields.push('描述');
    }
    
    if (!formData.publisherName) {
        result.isValid = false;
        result.missingFields.push('发布人公司');
    }
    
    if (!formData.publisherPhone) {
        result.isValid = false;
        result.missingFields.push('联系电话');
    }
    
    // 验证特定类型字段
    if (formData.infoType === 'job') {
        if (!formData.company) {
            result.isValid = false;
            result.missingFields.push('公司名称');
        }
        
        if (!formData.salary) {
            result.isValid = false;
            result.missingFields.push('服务费用');
        }
        
        if (!formData.location) {
            result.isValid = false;
            result.missingFields.push('服务区域');
        }
    } else if (formData.infoType === 'second-hand') {
        if (!formData.price) {
            result.isValid = false;
            result.missingFields.push('销售价格');
        }

        if (!formData.condition) {
            result.isValid = false;
            result.missingFields.push('销售单位');
        }

        if (!formData.itemLocation) {
            result.isValid = false;
            result.missingFields.push('交付地点');
        }
    }
    
    return result;
}

// 显示成功消息
function showSuccessMessage() {
    // 创建一个成功消息元素
    const successMessage = document.createElement('div');
    successMessage.className = 'success-message';
    successMessage.innerHTML = `
        <div style="
            position: fixed;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            background-color: #2ecc71;
            color: white;
            padding: 20px 40px;
            border-radius: 8px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.2);
            z-index: 10000;
            font-size: 18px;
            text-align: center;
        ">
            <p>信息已提交审核！</p>
        </div>
    `;
    
    // 添加到页面
    document.body.appendChild(successMessage);
    
    // 3秒后移除消息
    setTimeout(function() {
        successMessage.remove();
        
        // 提示用户跳转到相应页面
        const confirmAction = confirm('您想查看发布审核记录吗？');
        if (confirmAction) {
            window.location.href = 'user-center.html';
        }
    }, 3000);
}
