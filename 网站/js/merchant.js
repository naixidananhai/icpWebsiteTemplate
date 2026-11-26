document.addEventListener('DOMContentLoaded', () => {
    const form = document.getElementById('merchant-form');
    const success = document.getElementById('merchant-success');

    if (!form) return;

    form.addEventListener('submit', (event) => {
        event.preventDefault();
        const application = {
            id: `M${Date.now()}`,
            name: document.getElementById('merchant-name').value,
            code: document.getElementById('credit-code').value,
            type: document.getElementById('merchant-type').value,
            contact: document.getElementById('merchant-contact').value,
            phone: document.getElementById('merchant-phone').value,
            status: '待平台初审',
            createdAt: new Date().toLocaleString('zh-CN')
        };
        const applications = JSON.parse(localStorage.getItem('zlhtMerchantApplications') || '[]');
        applications.unshift(application);
        localStorage.setItem('zlhtMerchantApplications', JSON.stringify(applications.slice(0, 10)));
        if (success) {
            success.style.display = 'block';
        }
        form.reset();
    });
});
