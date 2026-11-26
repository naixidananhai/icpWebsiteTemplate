// 导入数据和工具函数
import { jobsData, secondHandData, getSafeImageUrl } from './data.js';

// 等待DOM加载完成
document.addEventListener('DOMContentLoaded', function() {
    // 加载热门企业咨询信息
    loadHotJobs();
    
    // 加载热门通讯设备销售
    loadHotSecondHand();
});

// 加载热门企业咨询信息
function loadHotJobs() {
    const hotJobsContainer = document.getElementById('hot-jobs');

    if (!hotJobsContainer) return;

    // 只显示前4条企业咨询作为热门
    const hotJobs = jobsData.slice(0, 3);

    if (hotJobs.length === 0) {
        hotJobsContainer.innerHTML = '<p class="loading">暂无热门企业咨询信息</p>';
        return;
    }

    // 清空容器
    hotJobsContainer.innerHTML = '';

    // 创建并添加企业咨询卡片
    hotJobs.forEach(job => {
        const jobCard = document.createElement('div');
        jobCard.className = 'job-card';
        
        const imageUrl = getSafeImageUrl('job', job.images && job.images.length > 0 ? job.images[0] : null);
        
        jobCard.innerHTML = `
            <div class="job-card-image">
            <a href="job-detail.html?id=${job.id}"> <img src="${imageUrl}" alt="${job.title}"></a>
            </div>
            <div class="job-card-content">
                <h3 class="job-card-title">
                    <a href="job-detail.html?id=${job.id}">${job.title}</a>
                </h3>
                <div class="job-card-info">
                    <span>${job.location}</span> | 
                    <span>${job.salary}</span>
                </div>
                <p class="job-card-desc">${truncateText(job.description, 100)}</p>
                <div class="card-footer">
                    <span>${job.publishDate}</span>
                </div>
            </div>
        `;
        
        hotJobsContainer.appendChild(jobCard);
    });
}

// 加载热门通讯设备销售
function loadHotSecondHand() {
    const hotSecondHandContainer = document.getElementById('hot-second-hand');

    if (!hotSecondHandContainer) return;

    // 只显示前4条通讯设备销售作为热门
    const hotSecondHand = secondHandData.slice(0, 3);

    if (hotSecondHand.length === 0) {
        hotSecondHandContainer.innerHTML = '<p class="loading">暂无热门通讯设备销售</p>';
        return;
    }

    // 清空容器
    hotSecondHandContainer.innerHTML = '';

    // 创建并添加通讯设备销售卡片
    hotSecondHand.forEach(item => {
        const itemCard = document.createElement('div');
        itemCard.className = 'second-hand-card';
        
        const imageUrl = getSafeImageUrl('secondHand', item.images && item.images.length > 0 ? item.images[0] : null);
        
        itemCard.innerHTML = `
            <div class="second-hand-card-image">
             <a href="second-hand-detail.html?id=${item.id}"><img src="${imageUrl}" alt="${item.title}"></a>
                
            </div>
            <div class="second-hand-card-content">
                <h3 class="second-hand-card-title">
                    <a href="second-hand-detail.html?id=${item.id}">${item.title}</a>
                </h3>
                <div class="second-hand-card-info">
                    <span class="price">¥${item.price.toLocaleString()}</span> |
                    <span>${item.condition}</span> | 
                    <span>${item.location}</span>
                </div>
                <p class="second-hand-card-desc">${truncateText(item.description, 100)}</p>
                <div class="card-footer">
                    <span>${item.publishDate}</span>
                </div>
            </div>
        `;
        
        hotSecondHandContainer.appendChild(itemCard);
    });
}

// 辅助函数：截断文本
function truncateText(text, maxLength) {
    if (!text) return '';
    if (text.length <= maxLength) return text;
    return text.substring(0, maxLength) + '...';
}