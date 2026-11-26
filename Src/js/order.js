import { jobsData, secondHandData } from './data.js';

const params = new URLSearchParams(window.location.search);
const type = params.get('type') || 'consult';
const id = parseInt(params.get('id') || '1', 10);
const summary = document.getElementById('order-summary');
const form = document.getElementById('order-form');
const success = document.getElementById('order-success');
const flow = document.getElementById('service-flow');

const isRental = type === 'rental';
const item = isRental
    ? secondHandData.find((entry) => entry.id === id) || secondHandData[0]
    : jobsData.find((entry) => entry.id === id) || jobsData[0];

const priceLabel = isRental ? `¥${item.price.toLocaleString()}/${item.condition}` : item.salary;

if (summary && item) {
    summary.innerHTML = `
        <div class="summary-row"><strong>业务类型</strong><span>${isRental ? '通讯设备销售' : '企业咨询'}</span></div>
        <div class="summary-row"><strong>服务名称</strong><span>${item.title}</span></div>
        <div class="summary-row"><strong>服务方</strong><span>${item.company || item.publisher.name}</span></div>
        <div class="summary-row"><strong>${isRental ? '销售价格' : '服务费用'}</strong><span>${priceLabel}</span></div>
        <div class="summary-row"><strong>${isRental ? '交付地点' : '服务区域'}</strong><span>${item.location}</span></div>
        <div class="summary-row"><strong>订单状态</strong><span class="status-tag">待确认</span></div>
    `;
}

if (flow && isRental) {
    flow.innerHTML = `
        <li>提交采购订单并填写联系人、数量和交付地址。</li>
        <li>平台审核设备库存、销售价格、配送和交付条件。</li>
        <li>完成支付或对公转账确认后安排设备发货。</li>
        <li>用户签收验收后处理售后、维修或争议事项。</li>
    `;
}

if (form) {
    form.addEventListener('submit', (event) => {
        event.preventDefault();

        const order = {
            id: `ZLHT${Date.now()}`,
            type: isRental ? '通讯设备销售' : '企业咨询',
            title: item.title,
            price: priceLabel,
            status: '待平台确认',
            createdAt: new Date().toLocaleString('zh-CN'),
            contact: document.getElementById('buyer-name').value,
            phone: document.getElementById('buyer-phone').value,
            company: document.getElementById('buyer-company').value,
            note: document.getElementById('service-note').value,
            payment: new FormData(form).get('payment')
        };

        const orders = JSON.parse(localStorage.getItem('zlhtOrders') || '[]');
        orders.unshift(order);
        localStorage.setItem('zlhtOrders', JSON.stringify(orders.slice(0, 20)));

        if (success) {
            success.style.display = 'block';
        }
        form.reset();
    });
}

