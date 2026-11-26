// 导入数据和工具函数
import { jobsData, getSafeImageUrl } from './data.js';

// 等待DOM加载完成
document.addEventListener('DOMContentLoaded', function() {
    // 从URL中获取企业咨询ID
    const jobId = getUrlParam('id');
    
    if (jobId) {
        // 加载企业咨询详情
        loadJobDetail(jobId);
    } else {
        // 如果没有ID参数，显示错误信息
        const jobDetailContainer = document.getElementById('job-detail');
        if (jobDetailContainer) {
            jobDetailContainer.innerHTML = '<div class="loading"><p>错误：未找到企业咨询</p><a href="job-list.html" class="btn btn-secondary">返回列表</a></div>';
        }
    }
});

// 从URL获取参数
function getUrlParam(name) {
    const urlParams = new URLSearchParams(window.location.search);
    return urlParams.get(name);
}

// 加载企业咨询详情
function loadJobDetail(jobId) {
    const jobDetailContainer = document.getElementById('job-detail');
    const publisherInfoContainer = document.getElementById('publisher-info');
    
    if (!jobDetailContainer || !publisherInfoContainer) return;
    
    // 根据ID查找企业咨询
    const job = jobsData.find(item => item.id === parseInt(jobId));
    
    if (!job) {
        jobDetailContainer.innerHTML = '<div class="loading"><p>错误：未找到该企业咨询</p><a href="job-list.html" class="btn btn-secondary">返回列表</a></div>';
        publisherInfoContainer.style.display = 'none';
        return;
    }
    
    // 加载企业咨询详情内容
    const imageUrl = getSafeImageUrl('job', job.images && job.images.length > 0 ? job.images[0] : null);
    
    jobDetailContainer.innerHTML = `
        <h1 class="detail-title">${job.title}</h1>
        <div class="detail-meta">
            <span><strong>服务费用：</strong>${job.salary}</span>
            <span><strong>服务区域：</strong>${job.location}</span>
            <span><strong>发布时间：</strong>${job.publishDate}</span>
        </div>
        <div class="detail-image">
            <img src="${imageUrl}" alt="${job.title}">
        </div>
        <div class="detail-content">
            <h3>服务内容</h3>
            <p>${job.description}</p>
            
            <h3>服务说明</h3>
            <p>${formatRequirements(job.requirements)}</p>
        </div>
        <div class="detail-actions">
            <a href="order.html?type=consult&id=${job.id}" class="btn btn-primary">预约并提交订单</a>
            <a href="rules.html" class="btn btn-secondary">查看平台规则</a>
        </div>
    `;
    
    // 加载发布人信息
    const publisherAvatar = getSafeImageUrl('avatar', job.publisher.avatar);
    
    publisherInfoContainer.innerHTML = `
        <h3>发布人信息</h3>
        <div class="publisher-details">
            <div class="publisher-avatar">
                <img src="${publisherAvatar}" alt="${job.publisher.name}">
            </div>
            <div class="publisher-text-info">
                <div class="publisher-name">发布人: ${job.publisher.name}</div>
                <div class="publisher-contact">
                <div class="dianhua">
			<div id="light" class="blank_content">
				<h2><span><a href="javascript:void(0)" onclick="document.getElementById('light').style.display='none';document.getElementById('fade').style.display='none'">关闭</a></span></h2>
				<div class="open">
					<h3>联系电话：${job.publisher.phone}</h3>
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

// 格式化服务说明（将换行符转换为HTML格式）
function formatRequirements(text) {
    if (!text) return '';
    return text.split('\n').map(line => `<p>${line}</p>`).join('');
}

