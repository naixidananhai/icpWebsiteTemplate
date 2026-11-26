document.addEventListener('DOMContentLoaded', () => {
    const form = document.getElementById('complaint-form');
    const success = document.getElementById('complaint-success');
    if (!form) return;
    form.addEventListener('submit', (event) => {
        event.preventDefault();
        const complaints = JSON.parse(localStorage.getItem('zlhtComplaints') || '[]');
        complaints.unshift({
            id: `C${Date.now()}`,
            type: document.getElementById('complaint-type').value,
            contact: document.getElementById('complaint-name').value,
            phone: document.getElementById('complaint-phone').value,
            status: '已受理',
            createdAt: new Date().toLocaleString('zh-CN')
        });
        localStorage.setItem('zlhtComplaints', JSON.stringify(complaints.slice(0, 20)));
        if (success) success.style.display = 'block';
        form.reset();
    });
});
