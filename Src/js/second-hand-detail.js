// 导入数据和工具函数
import { secondHandData, getSafeImageUrl } from './data.js';
import { packInfo } from './goods.js';

// 等待DOM加载完成
document.addEventListener('DOMContentLoaded', function() {
    // 从URL中获取通讯设备销售ID
    const itemId = getUrlParam('id');

    if (itemId) {
        // 加载通讯设备销售详情
        loadSecondHandDetail(itemId);
    } else {
        // 如果没有ID参数，显示错误信息
        const detailContainer = document.getElementById('second-hand-detail');
        if (detailContainer) {
            detailContainer.innerHTML = '<div class="loading"><p>错误：未找到通讯设备销售</p><a href="second-hand-list.html" class="btn btn-secondary">返回列表</a></div>';
        }
    }
});

// 从URL获取参数
function getUrlParam(name) {
    const urlParams = new URLSearchParams(window.location.search);
    return urlParams.get(name);
}

// 加载通讯设备销售详情
function loadSecondHandDetail(itemId) {
    const detailContainer = document.getElementById('second-hand-detail');
    const publisherInfoContainer = document.getElementById('publisher-info');

    if (!detailContainer || !publisherInfoContainer) return;

    // 根据ID查找通讯设备销售
    const item = secondHandData.find(item => item.id === parseInt(itemId));

    if (!item) {
        detailContainer.innerHTML = '<div class="loading"><p>错误：未找到该通讯设备销售</p><a href="second-hand-list.html" class="btn btn-secondary">返回列表</a></div>';
        publisherInfoContainer.style.display = 'none';
        return;
    }

    // 加载通讯设备销售详情内容
    const imageUrl = getSafeImageUrl('secondHand', item.images && item.images.length > 0 ? item.images[0] : null);

    detailContainer.innerHTML = `
        <h1 class="detail-title">${item.title}</h1>
        <div class="detail-meta">
            <span class="price"><strong>销售价格：</strong>¥${item.price.toLocaleString()}</span>
            <span><strong>销售单位：</strong>${item.condition}</span>
            <span><strong>交付地点：</strong>${item.location}</span>
            <span><strong>发布时间：</strong>${item.publishDate}</span>
        </div>
        <div class="detail-image">
            <img src="${imageUrl}" alt="${item.title}">
        </div>
        <div class="detail-content">
            <h3>${packInfo.说明标题 || "商品说明"}</h3>
            <p>${item.description}</p>
        </div>
        <div class="detail-actions">
            <a href="order.html?type=rental&id=${item.id}" class="btn btn-primary">立即购买并提交订单</a>
            <a href="rules.html" class="btn btn-secondary">查看销售规则</a>
        </div>
    `;
    
    // 加载发布人信息
    const publisherAvatar = getSafeImageUrl('avatar', item.publisher.avatar);
    
    publisherInfoContainer.innerHTML = `
        <h3>发布人信息</h3>
        <div class="publisher-details">
            <div class="publisher-avatar">
                <img src="${publisherAvatar}" alt="${item.publisher.name}">
            </div>
            <div class="publisher-text-info">
                <div class="publisher-name">发布人: ${item.publisher.name}</div>
                <div class="publisher-contact">
                    
                    <div class="dianhua">
			<div id="light" class="blank_content">
				<h2><span><a href="javascript:void(0)" onclick="document.getElementById('light').style.display='none';document.getElementById('fade').style.display='none'">关闭</a></span></h2>
				<div class="open">
					<h3>联系电话：${item.publisher.phone}</h3>
				</div>
			</div>
			<div id="fade" class="black_overlay"></div>
		
			<div class="boxed">
				<div class="center">
					<a href="javascript:void(0)" class="btn btn-secondary back-btn" onclick="document.getElementById('light').style.display='block'; document.getElementById('fade').style.display='block'">查看联系方式</a>
				</div>
			</div>
		</div>
                    
                </div>
            </div>
        </div>
    `;
}

