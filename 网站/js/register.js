// 等待DOM加载完成
document.addEventListener('DOMContentLoaded', function() {
    // 获取注册表单
    const registerForm = document.getElementById('register-form');
    
    if (registerForm) {
        // 监听表单提交
        registerForm.addEventListener('submit', function(event) {
            // 阻止表单默认提交
            event.preventDefault();
            
            // 获取表单数据
            const username = document.getElementById('reg-username').value;
            const password = document.getElementById('reg-password').value;
            const confirmPassword = document.getElementById('reg-confirm-password').value;
            const phone = document.getElementById('reg-phone').value;
            const email = document.getElementById('reg-email').value;
            const accountType = document.getElementById('account-type').value;
            
            // 验证表单
            const validationResult = validateRegisterForm(username, password, confirmPassword, phone, email, accountType);
            
            if (!validationResult.isValid) {
                alert(validationResult.message);
                return;
            }
            
            // 模拟注册过程
            simulateRegister(username, password, phone, email, accountType);
        });
    }
});

// 验证注册表单
function validateRegisterForm(username, password, confirmPassword, phone, email, accountType) {
    // 检查用户名
    if (!username || username.trim() === '') {
        return {
            isValid: false,
            message: '请输入用户名'
        };
    }
    
    // 检查用户名长度
    if (username.length < 3 || username.length > 20) {
        return {
            isValid: false,
            message: '用户名长度应在3-20个字符之间'
        };
    }
    
    // 检查密码
    if (!password || password.trim() === '') {
        return {
            isValid: false,
            message: '请输入密码'
        };
    }
    
    // 检查密码强度
    if (password.length < 6) {
        return {
            isValid: false,
            message: '密码长度至少为6个字符'
        };
    }
    
    // 检查确认密码
    if (password !== confirmPassword) {
        return {
            isValid: false,
            message: '两次输入的密码不一致'
        };
    }
    
    // 检查手机号码
    if (!phone || phone.trim() === '') {
        return {
            isValid: false,
            message: '请输入手机号码'
        };
    }
    
    // 简单的手机号验证
    const phoneRegex = /^1[3-9]\d{9}$/;
    if (!phoneRegex.test(phone)) {
        return {
            isValid: false,
            message: '请输入有效的手机号码'
        };
    }

    if (!accountType) {
        return {
            isValid: false,
            message: '请选择账号类型'
        };
    }
    
    // 如果提供了邮箱，验证邮箱格式
    if (email && email.trim() !== '') {
        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        if (!emailRegex.test(email)) {
            return {
                isValid: false,
                message: '请输入有效的邮箱地址'
            };
        }
    }
    
    return {
        isValid: true,
        message: '验证通过'
    };
}

// 模拟注册过程
function simulateRegister(username, password, phone, email, accountType) {
    // 在实际应用中，这里会发送请求到服务器进行注册
    // 这里只是简单模拟
    
    console.log('注册信息:', {
        username: username,
        phone: phone,
        email: email || '未提供',
        accountType: accountType
    });

    localStorage.setItem('zlhtUser', JSON.stringify({
        username: username,
        phone: phone,
        email: email || '',
        accountType: accountType
    }));
    
    // 模拟加载状态
    showLoadingState();
    
    // 模拟网络请求延迟
    setTimeout(function() {
        // 模拟注册成功
        showRegisterSuccess();
    }, 2000);
}

// 显示加载状态
function showLoadingState() {
    const submitBtn = document.querySelector('.submit-btn');
    if (submitBtn) {
        submitBtn.disabled = true;
        submitBtn.innerHTML = '注册中...';
    }
}

// 重置按钮状态
function resetButtonState() {
    const submitBtn = document.querySelector('.submit-btn');
    if (submitBtn) {
        submitBtn.disabled = false;
        submitBtn.innerHTML = '注册';
    }
}

// 显示注册成功
function showRegisterSuccess() {
    // 创建成功消息
    const successMessage = document.createElement('div');
    successMessage.className = 'register-success-message';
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
            <p>注册成功！</p>
            <p style="margin-top: 10px; font-size: 16px;">即将跳转到登录页面...</p>
        </div>
    `;
    
    // 添加到页面
    document.body.appendChild(successMessage);
    
    // 重置按钮状态
    resetButtonState();
    
    // 3秒后跳转到登录页面
    setTimeout(function() {
        window.location.href = 'login-platform.html';
    }, 3000);
}
