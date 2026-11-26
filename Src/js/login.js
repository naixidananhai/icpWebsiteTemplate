// 等待DOM加载完成
document.addEventListener('DOMContentLoaded', function() {
    // 获取登录表单
    const loginForm = document.getElementById('login-form');
    
    if (loginForm) {
        // 监听表单提交
        loginForm.addEventListener('submit', function(event) {
            // 阻止表单默认提交
            event.preventDefault();
            
            // 获取表单数据
            const username = document.getElementById('username').value;
            const password = document.getElementById('password').value;
            const rememberMe = document.getElementById('remember-me').checked;
            
            // 验证表单
            if (!validateLoginForm(username, password)) {
                return;
            }
            
            // 模拟登录过程
            simulateLogin(username, password, rememberMe);
        });
    }
});

// 验证登录表单
function validateLoginForm(username, password) {
    // 检查用户名
    if (!username || username.trim() === '') {
        alert('请输入用户名');
        return false;
    }
    
    // 检查密码
    if (!password || password.trim() === '') {
        alert('请输入密码');
        return false;
    }
    
    return true;
}

// 模拟登录过程
function simulateLogin(username, password, rememberMe) {
    // 在实际应用中，这里会发送请求到服务器验证用户名和密码
    // 这里只是简单模拟
    
    console.log('登录信息:', {
        username: username,
        rememberMe: rememberMe
    });
    
    // 模拟加载状态
    showLoadingState();
    
    // 模拟网络请求延迟
    setTimeout(function() {
        // 模拟登录成功（实际应用中应该根据服务器返回结果判断）
        // 这里简单地判断用户名和密码都不为空即可成功
        if (username && password) {
            // 保存登录状态（实际应用中可能使用localStorage或cookies）
            if (rememberMe) {
                localStorage.setItem('rememberedUser', username);
            } else {
                localStorage.removeItem('rememberedUser');
            }
            
            // 显示成功消息
            showLoginSuccess();
        } else {
            // 显示错误消息
            showLoginError('用户名或密码错误');
        }
    }, 1500);
}

// 显示加载状态
function showLoadingState() {
    const submitBtn = document.querySelector('.submit-btn');
    if (submitBtn) {
        submitBtn.disabled = true;
        submitBtn.innerHTML = '登录中...';
    }
}

// 重置按钮状态
function resetButtonState() {
    const submitBtn = document.querySelector('.submit-btn');
    if (submitBtn) {
        submitBtn.disabled = false;
        submitBtn.innerHTML = '登录';
    }
}

// 显示登录成功
function showLoginSuccess() {
    // 创建成功消息
    const successMessage = document.createElement('div');
    successMessage.className = 'login-success-message';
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
            <p>登录成功！</p>
        </div>
    `;
    
    // 添加到页面
    document.body.appendChild(successMessage);
    
    // 重置按钮状态
    resetButtonState();
    
    // 2秒后跳转到首页
    setTimeout(function() {
        window.location.href = 'user-center.html';
    }, 2000);
}

// 显示登录错误
function showLoginError(message) {
    alert(message);
    resetButtonState();
}

// 加载记住的用户名
function loadRememberedUsername() {
    const rememberedUser = localStorage.getItem('rememberedUser');
    const usernameInput = document.getElementById('username');
    const rememberMeCheckbox = document.getElementById('remember-me');
    
    if (rememberedUser && usernameInput) {
        usernameInput.value = rememberedUser;
        if (rememberMeCheckbox) {
            rememberMeCheckbox.checked = true;
        }
    }
}

// 页面加载时尝试填充记住的用户名
window.addEventListener('DOMContentLoaded', loadRememberedUsername);
