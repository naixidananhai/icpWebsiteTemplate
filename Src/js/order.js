import { jobsData, secondHandData } from './data.js';
import { goodsData, packInfo } from './goods.js';

const params = new URLSearchParams(window.location.search);
const sku = params.get('sku');
const type = params.get('type') || 'consult';
const id = parseInt(params.get('id') || '1', 10);
const summary = document.getElementById('order-summary');
const form = document.getElementById('order-form');
const success = document.getElementById('order-success');
const flow = document.getElementById('service-flow');

const isGoods = Boolean(sku);
const isRental = !isGoods && type === 'rental';

let item;
let bizLabel;
let titleLabel;
let priceLabel;

if (isGoods) {
    item = goodsData.find((entry) => entry.编号 === sku) || goodsData[0];
    bizLabel = packInfo.销售栏目 || '自营商品';
    titleLabel = packInfo.栏目名 || '自营商品';
    priceLabel = `¥${Number(item.价格).toLocaleString()}/${item.单位}`;
} else {
    item = isRental
        ? secondHandData.find((entry) => entry.id === id) || secondHandData[0]
        : jobsData.find((entry) => entry.id === id) || jobsData[0];
    bizLabel = isRental ? '交易信息' : '企业咨询';
    titleLabel = isRental ? '交易名称' : '服务名称';
    priceLabel = isRental ? `¥${Number(item.price).toLocaleString()}/${item.condition}` : item.salary;
}

function renderGoodsSummary(quantity) {
    const unitPrice = Number(item.价格);
    const total = unitPrice * quantity;
    summary.innerHTML = `
        <div class="summary-row"><strong>业务类型</strong><span>${bizLabel}</span></div>
        <div class="summary-row"><strong>项目名称</strong><span>${item.名称}（${item.编号}）</span></div>
        <div class="summary-row"><strong>单价</strong><span>${priceLabel}（含税）</span></div>
        <div class="summary-row"><strong>数量</strong><span><input type="number" id="order-qty" class="qty-input" min="1" max="999" value="${quantity}" aria-label="采购数量"> ${item.单位}</span></div>
        <div class="summary-row"><strong>合计</strong><span class="order-total">¥${total.toLocaleString()}</span></div>
        <div class="summary-row"><strong>订单状态</strong><span class="status-tag">待确认</span></div>
    `;
    const qtyInput = document.getElementById('order-qty');
    if (qtyInput) {
        qtyInput.addEventListener('input', () => {
            let value = parseInt(qtyInput.value, 10);
            if (!value || value < 1) { value = 1; }
            if (value > 999) { value = 999; }
            renderGoodsSummary(value);
            const next = document.getElementById('order-qty');
            if (next) { next.focus(); next.setSelectionRange(next.value.length, next.value.length); }
        });
    }
}

if (summary && item) {
    if (isGoods) {
        renderGoodsSummary(1);
    } else {
        summary.innerHTML = `
            <div class="summary-row"><strong>业务类型</strong><span>${bizLabel}</span></div>
            <div class="summary-row"><strong>${titleLabel}</strong><span>${item.title}</span></div>
            <div class="summary-row"><strong>服务方</strong><span>${item.company || item.publisher.name}</span></div>
            <div class="summary-row"><strong>${isRental ? '交易价格' : '服务费用'}</strong><span>${priceLabel}</span></div>
            <div class="summary-row"><strong>${isRental ? '交付地点' : '服务区域'}</strong><span>${item.location}</span></div>
            <div class="summary-row"><strong>订单状态</strong><span class="status-tag">待确认</span></div>
        `;
    }
}

if (flow && (isGoods || isRental)) {
    flow.innerHTML = `
        <li>提交订单并填写联系人、数量与交付信息。</li>
        <li>平台确认库存或服务排期、价格与交付条件。</li>
        <li>完成在线支付或对公转账确认后安排发货 / 实施。</li>
        <li>用户签收或验收后处理售后、复购与争议事项。</li>
    `;
}

if (form) {
    form.addEventListener('submit', (event) => {
        event.preventDefault();

        const qtyInput = document.getElementById('order-qty');
        const quantity = qtyInput ? Math.max(1, parseInt(qtyInput.value, 10) || 1) : 1;

        const order = {
            id: `ZLHT${Date.now()}`,
            type: bizLabel,
            sku: isGoods ? item.编号 : '',
            title: isGoods ? item.名称 : item.title,
            price: priceLabel,
            quantity: isGoods ? quantity : 1,
            total: isGoods ? `¥${(Number(item.价格) * quantity).toLocaleString()}` : priceLabel,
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
