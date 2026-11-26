document.addEventListener('DOMContentLoaded', () => {
    renderRows('order-list', getRows('zlhtOrders', defaultOrders), (order) => `
        <div class="dashboard-row">
            <span>${order.title}</span>
            <strong>${order.status}</strong>
        </div>
    `);

    renderRows('merchant-list', getRows('zlhtMerchantApplications', defaultMerchantApplications), (application) => `
        <div class="dashboard-row">
            <span>${application.name}</span>
            <strong>${application.status}</strong>
        </div>
    `);

    renderRows('post-list', getRows('zlhtPosts', defaultPosts), (post) => `
        <div class="dashboard-row">
            <span>${post.title}</span>
            <strong>${post.status}</strong>
        </div>
    `);

    renderRows('complaint-list', getRows('zlhtComplaints', defaultComplaints), (complaint) => `
        <div class="dashboard-row">
            <span>${complaint.type}</span>
            <strong>${complaint.status}</strong>
        </div>
    `);
});

function renderRows(containerId, rows, render) {
    const container = document.getElementById(containerId);
    if (!container || rows.length === 0) return;
    container.innerHTML = rows.slice(0, 5).map(render).join('');
}

function getRows(storageKey, defaults) {
    const stored = JSON.parse(localStorage.getItem(storageKey) || '[]');
    return stored.length > 0 ? stored : defaults;
}

const defaultOrders = [
    { title: '企业管理咨询年度顾问', status: '履约中' },
    { title: '商务笔记本电脑', status: '待支付确认' },
    { title: '会议投影仪', status: '已完成' }
];

const defaultMerchantApplications = [
    { name: '壹贰叁肆伍（吉林省）企业管理有限公司', status: '已通过' },
    { name: '吉林省元禾科技有限公司', status: '已通过' },
    { name: '吉林省云隐科技有限公司', status: '已通过' },
    { name: '长春铂弘商务服务有限公司', status: '已通过' }
];

const defaultPosts = [
    { title: '软件项目立项与实施咨询', status: '已发布' },
    { title: '企业网络设备', status: '已发布' },
    { title: '数据安全与合规咨询', status: '待复核' }
];

const defaultComplaints = [
    { type: '通讯设备交付时间确认', status: '已处理' },
    { type: '发票开具进度咨询', status: '处理中' }
];
