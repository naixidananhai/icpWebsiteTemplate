// 导入数据和工具函数
import { jobsData, getSafeImageUrl } from './data.js';

// 等待DOM加载完成
document.addEventListener('DOMContentLoaded', function() {
    // 加载企业咨询列表
    loadJobList();
});

// 加载企业咨询列表
function loadJobList() {
    const jobListContainer = document.getElementById('job-list');
    
    if (!jobListContainer) return;
    
    // 清空容器
    jobListContainer.innerHTML = '';
    
    if (jobsData.length === 0) {
        jobListContainer.innerHTML = '<p class="loading">暂无企业咨询</p>';
        return;
    }
    
    // 创建并添加企业咨询列表项
    jobsData.forEach(job => {
        const jobItem = document.createElement('div');
        jobItem.className = 'job-list-item';
        
        const imageUrl = getSafeImageUrl('job', job.images && job.images.length > 0 ? job.images[0] : null);
        
        jobItem.innerHTML = `
            <a href="job-detail.html?id=${job.id}">
                <div class="list-item-image">
                    <img src="${imageUrl}" alt="${job.title}">
                </div>
                <div class="list-item-content">
                    <h3 class="list-item-title">${job.title}</h3>
                    <div class="list-item-info">
                        <span>${job.location}</span> | 
                        <span>${job.salary}</span> | 
                        <span>发布时间：${job.publishDate}</span>
                    </div>
                    <p class="list-item-desc">${truncateText(job.description, 150)}</p>
                </div>
            </a>
        `;
        
        jobListContainer.appendChild(jobItem);
    });
}

// 辅助函数：截断文本
function truncateText(text, maxLength) {
    if (!text) return '';
    if (text.length <= maxLength) return text;
    return text.substring(0, maxLength) + '...';
}