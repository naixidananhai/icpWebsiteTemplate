import { secondHandData } from './data.js';

document.addEventListener('DOMContentLoaded', () => {
    renderPartners();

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

function renderPartners() {
    const grid = document.getElementById('partner-grid');
    if (!grid) return;

    const groups = [];
    secondHandData.forEach((entry) => {
        const name = entry.publisher && entry.publisher.name;
        if (!name) return;
        let group = groups.find((item) => item.name === name);
        if (!group) {
            group = { name, titles: [] };
            groups.push(group);
        }
        if (group.titles.length < 2 && group.titles.indexOf(entry.title) === -1) {
            group.titles.push(entry.title);
        }
    });

    if (groups.length === 0) {
        grid.innerHTML = '<div class="overview-card"><h3>暂无入驻服务商</h3><p>审核通过的服务商会在这里展示。</p></div>';
        return;
    }

    grid.innerHTML = groups.slice(0, 4).map((group) => `
        <div class="overview-card">
            <h3>${group.name}</h3>
            <p>主营${group.titles.join('、')}。</p>
            <div class="tag-list"><span>已入驻</span><span>已通过审核</span></div>
        </div>
    `).join('');
}
