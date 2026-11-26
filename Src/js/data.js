// 平台数据 - 企业咨询
const jobsData = [
    {
        id: 1,
        title: "企业管理咨询年度顾问",
        company: "壹贰叁肆伍（吉林省）企业管理有限公司",
        salary: "¥3,000/月起",
        location: "线上服务 / 全国",
        description: "面向中小企业提供经营诊断、组织流程梳理、岗位职责优化和管理制度搭建等付费咨询服务，按月跟进落地执行。",
        requirements: "1. 适合初创企业、成长型企业和项目制团队\n2. 服务包含现状访谈、问题清单、改进方案和月度复盘\n3. 可根据企业规模定制服务周期和交付清单\n4. 支持线上会议与现场走访相结合",
        images: ["../images/job.webp"],
        publishDate: "2026-9-08",
        publisher: {
            id: 101,
            name: "壹贰叁肆伍（吉林省）企业管理有限公司",
            phone: "登录后可见",
            avatar: ""
        }
    },
    {
        id: 2,
        title: "软件项目立项与实施咨询",
        company: "吉林省元禾科技有限公司",
        salary: "¥1,200/次起",
        location: "线上服务 / 全国",
        description: "为企业软件项目提供需求梳理、预算评估、实施计划、供应商沟通和验收标准设计，帮助企业降低项目沟通成本。",
        requirements: "1. 适合准备建设官网、管理系统、小程序或数据平台的企业\n2. 交付需求清单、功能优先级和实施建议\n3. 可陪同参与供应商方案评审\n4. 咨询周期通常为3至10个工作日",
        images: ["../images/job.webp"],
        publishDate: "2026-9-08",
        publisher: {
            id: 102,
            name: "吉林省元禾科技有限公司",
            phone: "登录后可见",
            avatar: ""
        }
    },
    {
        id: 3,
        title: "IT运维与设备采购咨询",
        company: "吉林省云隐科技有限公司",
        salary: "¥800/次起",
        location: "线上服务 / 远程支持",
        description: "为办公网络、电脑终端、打印设备、会议设备等采购与运维场景提供方案咨询，包含配置建议、预算对比和运维计划。",
        requirements: "1. 适合办公室扩容、设备更新和新公司开办场景\n2. 提供设备清单、采购建议和维护周期建议\n3. 支持现场勘查，费用另行确认\n4. 可与通讯设备销售服务组合购买",
        images: ["../images/job.webp"],
        publishDate: "2026-9-08",
        publisher: {
            id: 103,
            name: "吉林省云隐科技有限公司",
            phone: "登录后可见",
            avatar: ""
        }
    },
    {
        id: 4,
        title: "企业资质与材料整理咨询",
        company: "长春铂弘商务服务有限公司",
        salary: "¥1,500/项起",
        location: "线上服务 / 全国",
        description: "协助企业梳理项目申报、合作入驻、平台备案等材料清单，提供资料规范性检查、目录整理和提交前审核建议。",
        requirements: "1. 适合需要整理企业基础资料、合同资料和平台入驻材料的客户\n2. 服务不包含行政审批代办承诺\n3. 交付材料清单、缺项提示和优化建议\n4. 可按单项或批量材料计费",
        images: ["../images/job.webp"],
        publishDate: "2026-9-08",
        publisher: {
            id: 104,
            name: "长春铂弘商务服务有限公司",
            phone: "登录后可见",
            avatar: ""
        }
    },
    {
        id: 5,
        title: "数据安全与合规咨询",
        company: "吉林省云隐科技有限公司",
        salary: "¥2,000/次起",
        location: "线上服务 / 全国",
        description: "围绕企业网站、小程序、客户信息管理和办公数据流转，提供基础数据安全检查、制度建议和风险提示。",
        requirements: "1. 适合已上线网站、APP、小程序或管理后台的企业\n2. 服务包含信息收集点梳理、权限建议和备份建议\n3. 不替代专业审计报告或法律意见\n4. 可按月提供持续咨询",
        images: ["../images/job.webp"],
        publishDate: "2026-9-08",
        publisher: {
            id: 103,
            name: "吉林省云隐科技有限公司",
            phone: "登录后可见",
            avatar: ""
        }
    },
    {
        id: 6,
        title: "企业数字化培训咨询",
        company: "壹贰叁肆伍（吉林省）企业管理有限公司",
        salary: "¥2,800/场起",
        location: "线上服务 / 全国",
        description: "为企业团队提供办公软件协同、线上营销工具、基础数据管理和信息化流程使用培训，支持半天或全天定制课程。",
        requirements: "1. 适合企业内训、门店培训和项目启动培训\n2. 可按岗位定制课程内容\n3. 支持10至50人规模培训\n4. 提供课件、签到表和培训反馈表",
        images: ["../images/job.webp"],
        publishDate: "2026-9-08",
        publisher: {
            id: 101,
            name: "壹贰叁肆伍（吉林省）企业管理有限公司",
            phone: "登录后可见",
            avatar: ""
        }
    }
];

// 平台数据 - 通讯设备销售
const secondHandData = [
    {
        id: 1,
        title: "商务笔记本电脑",
        price: 3680,
        condition: "台",
        location: "线上下单 / 全国配送",
        description: "销售商务办公笔记本电脑，适合企业办公、项目组和移动办公场景。设备出厂前完成基础检测和系统初始化，可按需安装常用办公软件。",
        images: ["../images/new/1.webp"],
        publishDate: "2026-9-08",
        publisher: {
            id: 102,
            name: "吉林省元禾科技有限公司",
            phone: "登录后可见",
            avatar: ""
        }
    },
    {
        id: 2,
        title: "会议投影仪",
        price: 2580,
        condition: "台",
        location: "线上下单 / 全国配送",
        description: "高清投影仪销售，适用于会议、培训、路演和展示。可搭配幕布、连接线和现场调试服务，批量采购价格可另行协商。",
        images: ["../images/new/2.webp"],
        publishDate: "2026-9-08",
        publisher: {
            id: 104,
            name: "长春铂弘商务服务有限公司",
            phone: "登录后可见",
            avatar: ""
        }
    },
    {
        id: 3,
        title: "网络会议设备套装",
        price: 3200,
        condition: "套",
        location: "线上下单 / 全国配送",
        description: "销售会议摄像头、全向麦克风、音箱和支架组合套装，适合线上会议、远程培训和项目评审。可提供使用指导和现场布置建议。",
        images: ["../images/new/3.webp"],
        publishDate: "2026-9-08",
        publisher: {
            id: 103,
            name: "吉林省云隐科技有限公司",
            phone: "登录后可见",
            avatar: ""
        }
    },
    {
        id: 4,
        title: "企业网络设备",
        price: 1580,
        condition: "套",
        location: "线上下单 / 全国配送",
        description: "路由器、交换机和无线AP等网络设备销售，适用于企业办公、展会活动和网络建设。支持基础组网建议和现场调试。",
        images: ["../images/new/4.webp"],
        publishDate: "2026-9-08",
        publisher: {
            id: 103,
            name: "吉林省云隐科技有限公司",
            phone: "登录后可见",
            avatar: ""
        }
    },
    {
        id: 5,
        title: "打印复印一体机",
        price: 4200,
        condition: "台",
        location: "线上下单 / 全国配送",
        description: "办公打印、复印、扫描一体机销售，适合办公室、项目驻场和企业资料处理。可根据打印量选择基础款或高速款。",
        images: ["../images/new/5.webp"],
        publishDate: "2026-9-08",
        publisher: {
            id: 104,
            name: "长春铂弘商务服务有限公司",
            phone: "登录后可见",
            avatar: ""
        }
    },
    {
        id: 6,
        title: "移动办公平板",
        price: 2980,
        condition: "台",
        location: "线上下单 / 全国配送",
        description: "平板电脑销售，适合展会签到、门店演示、移动办公和培训课堂。设备支持批量交付，可按需求安装指定应用。",
        images: ["../images/new/6.webp"],
        publishDate: "2026-9-08",
        publisher: {
            id: 102,
            name: "吉林省元禾科技有限公司",
            phone: "登录后可见",
            avatar: ""
        }
    }
];

// 默认图片路径（当实际图片不存在时使用）
const defaultImages = {
    job: "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='100%25' height='100%25' viewBox='0 0 800 400'%3E%3Cdefs%3E%3CradialGradient id='a' cx='400' cy='200' r='50%25' gradientUnits='userSpaceOnUse'%3E%3Cstop offset='0' stop-color='%233498db'/%3E%3Cstop offset='1' stop-color='%232980b9'/%3E%3C/radialGradient%3E%3C/defs%3E%3Crect fill='%23f5f5f5' width='800' height='400'/%3E%3Crect fill='url(%23a)' width='800' height='400'/%3E%3Ctext fill='%23ffffff' font-family='Arial,sans-serif' font-size='36' font-weight='bold' text-anchor='middle' x='400' y='215'%3E企业咨询%3C/text%3E%3C/svg%3E",
    secondHand: "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='100%25' height='100%25' viewBox='0 0 800 400'%3E%3Cdefs%3E%3CradialGradient id='a' cx='400' cy='200' r='50%25' gradientUnits='userSpaceOnUse'%3E%3Cstop offset='0' stop-color='%239b59b6'/%3E%3Cstop offset='1' stop-color='%238e44ad'/%3E%3C/radialGradient%3E%3C/defs%3E%3Crect fill='%23f5f5f5' width='800' height='400'/%3E%3Crect fill='url(%23a)' width='800' height='400'/%3E%3Ctext fill='%23ffffff' font-family='Arial,sans-serif' font-size='36' font-weight='bold' text-anchor='middle' x='400' y='215'%3E通讯设备销售%3C/text%3E%3C/svg%3E",
    avatar: "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='100%25' height='100%25' viewBox='0 0 200 200'%3E%3Cdefs%3E%3CradialGradient id='a' cx='100' cy='100' r='50%25' gradientUnits='userSpaceOnUse'%3E%3Cstop offset='0' stop-color='%233498db'/%3E%3Cstop offset='1' stop-color='%232980b9'/%3E%3C/radialGradient%3E%3C/defs%3E%3Ccircle fill='url(%23a)' cx='100' cy='100' r='100'/%3E%3Ctext fill='%23ffffff' font-family='Arial,sans-serif' font-size='80' font-weight='bold' text-anchor='middle' x='100' y='130'%3E用%3C/text%3E%3C/svg%3E"
};

// 工具函数：获取安全的图片URL
export function getSafeImageUrl(type, originalUrl) {
    if (originalUrl && originalUrl.trim()) {
        return originalUrl;
    }
    return defaultImages[type] || defaultImages.job;
}

// 导出数据
export { jobsData, secondHandData };

