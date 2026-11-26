import { jobsData, secondHandData } from './data.js';
import { goodsData } from './goods.js';

document.addEventListener('DOMContentLoaded', () => {
    renderRows('order-list', getRows('zlhtOrders', defaultOrders()), (order) => `
        <div class="dashboard-row">
            <span>${order.title}${order.total ? ' · ' + order.total : ''}</span>
            <strong>${order.status}</strong>
        </div>
    `);

    renderRows('merchant-list', getRows('zlhtMerchantApplications', defaultMerchantApplications()), (application) => `
        <div class="dashboard-row">
            <span>${application.name}</span>
            <strong>${application.status}</strong>
        </div>
    `);

    renderRows('post-list', getRows('zlhtPosts', defaultPosts()), (post) => `
        <div class="dashboard-row">
            <span>${post.title}</span>
            <strong>${post.status}</strong>
        </div>
    `);

    renderRows('complaint-list', getRows('zlhtComplaints', defaultComplaints()), (complaint) => `
        <div class="dashboard-row">
            <span>${complaint.type}</span>
            <strong>${complaint.status}</strong>
        </div>
    `);
});

function renderRows(containerId, rows, render) {
    const container = document.getElementById(containerId);
    if (!container) return;
    if (rows.length === 0) {
        container.innerHTML = '<div class="dashboard-row"><span>暂无记录</span><strong>-</strong></div>';
        return;
    }
    container.innerHTML = rows.slice(0, 5).map(render).join('');
}

function getRows(storageKey, defaults) {
    const stored = JSON.parse(localStorage.getItem(storageKey) || '[]');
    return stored.length > 0 ? stored : defaults;
}

function defaultOrders() {
    const goods = goodsData.slice(0, 3);
    if (goods.length > 0) {
        const statuses = ['待支付确认', '履约中', '已完成'];
        return goods.map((entry, index) => ({
            title: entry.名称,
            total: `¥${Number(entry.价格).toLocaleString()}`,
            status: statuses[index % statuses.length]
        }));
    }
    return [{ title: '平台服务订单', total: '', status: '履约中' }];
}

function defaultMerchantApplications() {
    const self = getSelfName();
    const names = [];
    secondHandData.forEach((entry) => {
        const name = entry.publisher && entry.publisher.name;
        if (name && name !== self && names.indexOf(name) === -1) { names.push(name); }
    });
    return names.slice(0, 4).map((name) => ({ name, status: '已通过' }));
}

function getSelfName() {
    const nodes = document.querySelectorAll('.dashboard-card p');
    for (const node of nodes) {
        const text = node.textContent || '';
        if (text.indexOf('账号名称') === 0 || text.indexOf('账号名称：') === 0) {
            return text.replace('账号名称：', '').replace('账号名称', '').trim();
        }
    }
    return '';
}

function defaultPosts() {
    const statuses = ['已发布', '已发布', '待复核'];
    return jobsData.slice(0, 3).map((entry, index) => ({
        title: entry.title,
        status: statuses[index % statuses.length]
    }));
}

function defaultComplaints() {
    return [
        { type: '订单交付时间确认', status: '已处理' },
        { type: '发票开具进度咨询', status: '处理中' }
    ];
}
