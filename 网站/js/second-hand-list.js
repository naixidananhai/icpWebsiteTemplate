// 导入数据和工具函数
import { secondHandData, getSafeImageUrl } from './data.js';

// 等待DOM加载完成
document.addEventListener('DOMContentLoaded', function() {
    // 加载通讯设备销售列表
    loadSecondHandList();
});

// 加载通讯设备销售列表
function loadSecondHandList() {
    const secondHandListContainer = document.getElementById('second-hand-list');

    if (!secondHandListContainer) return;

    // 清空容器
    secondHandListContainer.innerHTML = '';

    if (secondHandData.length === 0) {
        secondHandListContainer.innerHTML = '<p class="loading">暂无通讯设备销售</p>';
        return;
    }

    // 创建并添加通讯设备销售列表项
    secondHandData.forEach(item => {
        const listItem = document.createElement('div');
        listItem.className = 'second-hand-list-item';
        
        const imageUrl = getSafeImageUrl('secondHand', item.images && item.images.length > 0 ? item.images[0] : null);
        
        listItem.innerHTML = `
            <a href="second-hand-detail.html?id=${item.id}">
                <div class="list-item-image">
                    <img src="${imageUrl}" alt="${item.title}">
                </div>
                <div class="list-item-content">
                    <h3 class="list-item-title">${item.title}</h3>
                    <div class="list-item-info">
                        <span class="price">¥${item.price.toLocaleString()}</span> |
                        <span>${item.condition}</span> | 
                        <span>${item.location}</span> | 
                        <span>发布时间：${item.publishDate}</span>
                    </div>
                    <p class="list-item-desc">${truncateText(item.description, 150)}</p>
                </div>
            </a>
        `;
        
        secondHandListContainer.appendChild(listItem);
    });
}

// 辅助函数：截断文本
function truncateText(text, maxLength) {
    if (!text) return '';
    if (text.length <= maxLength) return text;
    return text.substring(0, maxLength) + '...';
}