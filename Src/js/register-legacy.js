// 遗留注册页表单校验（原 jQuery 版本改写为原生 JS，去掉对 jQuery 的依赖）
(function () {
	var errorName = false;
	var errorPassword = false;
	var errorCheckPassword = false;
	var errorEmail = false;
	var errorCheck = false;

	function pick(id) {
		return document.getElementById(id);
	}

	function tipOf(el) {
		if (!el) { return null; }
		var next = el.nextElementSibling;
		while (next && !next.classList.contains('error_tip')) { next = next.nextElementSibling; }
		return next;
	}

	function showTip(el, msg) {
		var tip = tipOf(el);
		if (!tip) { return; }
		tip.textContent = msg;
		tip.style.display = 'block';
	}

	function hideTip(el) {
		var tip = tipOf(el);
		if (tip) { tip.style.display = 'none'; }
	}

	function checkUserName() {
		var el = pick('user_name');
		if (!el) { return; }
		var len = el.value.length;
		if (len < 5 || len > 20) {
			showTip(el, '请输入5-20个字符的用户名');
			errorName = true;
		} else {
			hideTip(el);
			errorName = false;
		}
	}

	function checkPwd() {
		var el = pick('pwd');
		if (!el) { return; }
		var len = el.value.length;
		if (len < 8 || len > 20) {
			showTip(el, '密码最少8位，最长20位');
			errorPassword = true;
		} else {
			hideTip(el);
			errorPassword = false;
		}
	}

	function checkCpwd() {
		var pwd = pick('pwd');
		var cpwd = pick('cpwd');
		if (!pwd || !cpwd) { return; }
		if (pwd.value !== cpwd.value) {
			showTip(cpwd, '两次输入的密码不一致');
			errorCheckPassword = true;
		} else {
			hideTip(cpwd);
			errorCheckPassword = false;
		}
	}

	function checkEmail() {
		var el = pick('email');
		if (!el) { return; }
		var re = /^[a-z0-9][\w.\-]*@[a-z0-9\-]+(\.[a-z]{2,5}){1,2}$/;
		if (re.test(el.value)) {
			hideTip(el);
			errorEmail = false;
		} else {
			showTip(el, '你输入的邮箱格式不正确');
			errorEmail = true;
		}
	}

	document.addEventListener('DOMContentLoaded', function () {
		var userName = pick('user_name');
		var pwd = pick('pwd');
		var cpwd = pick('cpwd');
		var email = pick('email');
		var allow = pick('allow');
		var form = pick('reg_form');

		if (userName) { userName.addEventListener('blur', checkUserName); }
		if (pwd) { pwd.addEventListener('blur', checkPwd); }
		if (cpwd) { cpwd.addEventListener('blur', checkCpwd); }
		if (email) { email.addEventListener('blur', checkEmail); }

		if (allow) {
			allow.addEventListener('click', function () {
				var span = allow.nextElementSibling;
				while (span && !span.classList.contains('error_tip')) { span = span.nextElementSibling; }
				if (allow.checked) {
					errorCheck = false;
					if (span) { span.style.display = 'none'; }
				} else {
					errorCheck = true;
					if (span) {
						span.textContent = '请勾选同意';
						span.style.display = 'block';
					}
				}
			});
		}

		if (form) {
			form.addEventListener('submit', function (e) {
				checkUserName();
				checkPwd();
				checkCpwd();
				checkEmail();
				var ok = !errorName && !errorPassword && !errorCheckPassword && !errorEmail && !errorCheck;
				if (!ok) { e.preventDefault(); }
			});
		}
	});
})();
