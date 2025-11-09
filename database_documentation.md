# AlustarsCRM 数据库文档

## 概述

AlustarsCRM 是一个为外贸项目管理设计的现代化CRM系统。本数据库设计支持客户关系管理、项目管理、销售流程、采购管理、物流单证、财务管理等功能模块。

## 数据库结构

### 1. 系统与用户表

#### User（用户表）
存储系统用户的基本信息。
- `id`: 用户唯一标识符，使用 cuid 生成
- `email`: 用户邮箱，唯一
- `password`: 密码（加密存储）
- `firstName`: 名字
- `lastName`: 姓氏
- `company`: 公司名称
- `role`: 用户角色
- `avatar`: 头像 URL
- `createdAt`: 创建时间
- `updatedAt`: 更新时间
- `isActive`: 是否激活

#### Role（角色表）
定义系统中的角色。
- `id`: 角色唯一标识符
- `name`: 角色名称，唯一
- `description`: 角色描述
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### Permission（权限表）
定义系统中的权限。
- `id`: 权限唯一标识符
- `name`: 权限名称，唯一
- `description`: 权限描述
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### RolePermission（角色权限关联表）
关联角色与权限的多对多关系。
- `id`: 关联记录唯一标识符
- `roleId`: 角色ID
- `permissionId`: 权限ID
- `createdAt`: 创建时间

#### Session（会话表）
存储用户登录会话信息。
- `id`: 会话唯一标识符
- `userId`: 用户ID
- `token`: 会话令牌，唯一
- `expiresAt`: 过期时间
- `createdAt`: 创建时间

#### AuditLog（审计日志表）
记录系统操作日志。
- `id`: 审计日志唯一标识符
- `userId`: 操作用户ID
- `operation`: 操作类型（CREATE, UPDATE, DELETE, READ）
- `entityType`: 实体类型
- `entityId`: 实体ID
- `before`: 操作前状态（JSON格式）
- `after`: 操作后状态（JSON格式）
- `timestamp`: 时间戳
- `ipAddress`: IP地址
- `userAgent`: 用户代理

### 2. 客户与联系人表

#### Customer（客户表）
存储客户信息。
- `id`: 客户唯一标识符
- `name`: 客户简称
- `companyFullName`: 公司全称
- `email`: 邮箱
- `phone`: 电话
- `country`: 国家
- `address`: 地址
- `creditLevel`: 信用等级（AA, A, B, C）
- `taxId`: 税号
- `currency`: 货币类型，默认 'USD'
- `language`: 语言，默认 'en'
- `ndaUrl`: NDA文件URL
- `companyLogo`: 公司Logo URL
- `segment`: 客户分段
- `grade`: 客户等级（向后兼容）
- `ownerId`: 负责人ID
- `status`: 状态，默认 'Active'
- `notes`: 备注
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### Contact（联系人表）
存储客户联系人信息。
- `id`: 联系人唯一标识符
- `customerId`: 客户ID
- `name`: 联系人姓名
- `title`: 职位
- `email`: 邮箱
- `phone`: 电话
- `wechat`: 微信
- `isPrimary`: 是否为主联系人
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### Lead（线索表）
存储销售线索信息。
- `id`: 线索唯一标识符
- `name`: 联系人姓名
- `company`: 公司名称
- `title`: 职位
- `email`: 邮箱
- `phone`: 电话
- `source`: 来源
- `status`: 状态，默认 'New'
- `priority`: 优先级，默认 'Medium'
- `estimatedValue`: 预估价值
- `ownerId`: 负责人ID
- `notes`: 备注
- `lastContactedAt`: 最后联系时间
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### CommunicationLog（通信日志表）
记录与客户的通信历史。
- `id`: 通信日志唯一标识符
- `customerId`: 客户ID
- `channel`: 通信渠道（email, phone, meeting, other）
- `content`: 通信内容
- `timestamp`: 时间戳
- `createdBy`: 创建人ID

### 3. 项目与工作流表

#### Project（项目表）
存储项目信息。
- `id`: 项目唯一标识符
- `projectNumber`: 项目编号，唯一
- `name`: 项目名称
- `description`: 项目描述
- `customerId`: 客户ID
- `ownerId`: 负责人ID
- `leadId`: 线索ID
- `projectType`: 项目类型（Standard, Customized, Repeat）
- `stageFlow`: 项目阶段流程（JSON格式）
- `targetMargin`: 目标利润率
- `budget`: 预算
- `budgetCurrency`: 预算货币，默认 'CNY'
- `estimatedValue`: 预估销售额
- `currency`: 客户货币，默认 'USD'
- `startDate`: 开始日期
- `endDate`: 结束日期
- `status`: 项目状态，默认 'Active'
- `stage`: 项目阶段，默认 'Prospecting'
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### WorkflowDefinition（工作流定义表）
定义工作流模板。
- `id`: 工作流定义唯一标识符
- `name`: 工作流名称
- `version`: 版本，默认 '1.0'
- `description`: 描述
- `jsonSchema`: 工作流定义JSON
- `nodes`: 节点定义数组
- `edges`: 边定义数组
- `isActive`: 是否激活
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### WorkflowInstance（工作流实例表）
存储工作流实例。
- `id`: 工作流实例唯一标识符
- `definitionId`: 定义ID
- `projectId`: 项目ID
- `status`: 状态，默认 'Active'
- `currentContext`: 当前上下文
- `createdAt`: 创建时间
- `updatedAt`: 更新时间
- `completedAt`: 完成时间

#### WorkflowNodeInstance（工作流节点实例表）
存储工作流节点实例。
- `id`: 节点实例唯一标识符
- `instanceId`: 实例ID
- `nodeId`: 节点ID
- `status`: 状态，默认 'Pending'
- `assignedTo`: 分配给
- `completedAt`: 完成时间
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### WorkflowAction（工作流操作表）
记录工作流操作。
- `id`: 操作唯一标识符
- `instanceId`: 实例ID
- `nodeId`: 节点ID
- `action`: 操作类型
- `performedBy`: 执行人ID
- `payload`: 有效载荷
- `createdAt`: 创建时间

#### ProjectDocument（项目文档表）
存储项目相关文档。
- `id`: 文档唯一标识符
- `projectId`: 项目ID
- `name`: 文档名称
- `path`: 文件路径
- `size`: 文件大小
- `type`: 文件类型
- `category`: 分类，默认 'Other'
- `version`: 版本，默认 '1.0'
- `parentId`: 父文档ID
- `isLatest`: 是否为最新版本
- `description`: 描述
- `visibility`: 可见性，默认 'Project'
- `status`: 状态，默认 'Active'
- `uploadedBy`: 上传人ID
- `createdAt`: 创建时间
- `updatedAt`: 更新时间
- `archivedAt`: 归档时间

#### Milestone（里程碑表）
存储项目里程碑。
- `id`: 里程碑唯一标识符
- `projectId`: 项目ID
- `name`: 里程碑名称
- `description`: 描述
- `plannedAt`: 计划时间
- `actualAt`: 实际时间
- `status`: 状态，默认 'Pending'
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

### 4. 销售管理表

#### Quotation（报价表）
存储报价信息。
- `id`: 报价唯一标识符
- `quotationNumber`: 报价单编号，唯一
- `projectId`: 项目ID
- `customerId`: 客户ID
- `currency`: 报价货币，默认 'USD'
- `baseCurrency`: 基准货币，默认 'CNY'
- `exchangeRate`: 汇率，默认 7.0
- `exchangeDate`: 汇率日期
- `incoterm`: 贸易条款
- `portOfLoading`: 起运港
- `portOfDestination`: 目的港
- `shippingMethod`: 运输方式
- `validUntil`: 有效期
- `status`: 状态，默认 'Draft'
- `version`: 版本，默认 '1.0'
- `notes`: 备注
- `terms`: 条款
- `createdAt`: 创建时间
- `updatedAt`: 更新时间
- `acceptedAt`: 接受时间
- `sentAt`: 发送时间
- `rejectedAt`: 拒绝时间

#### QuotationItem（报价项目表）
存储报价明细项目。
- `id`: 项目唯一标识符
- `quotationId`: 报价ID
- `partNumber`: 部件号
- `description`: 描述
- `quantity`: 数量
- `unitPrice`: 单价
- `baseUnitPrice`: 基准单价
- `taxRate`: 税率，默认 0.0
- `createdAt`: 创建时间

#### Contract（合同表）
存储合同信息。
- `id`: 合同唯一标识符
- `contractNumber`: 合同编号，唯一
- `projectId`: 项目ID
- `quotationId`: 报价ID
- `piId`: 形式发票ID
- `customerId`: 客户ID
- `title`: 合同标题
- `description`: 描述
- `parties`: 合同双方信息（JSON）
- `terms`: 合同条款
- `totalValue`: 总价值
- `currency`: 货币，默认 'USD'
- `baseTotalValue`: 基准总价值
- `baseCurrency`: 基准货币，默认 'CNY'
- `exchangeRate`: 汇率，默认 7.0
- `exchangeDate`: 汇率日期
- `effectiveAt`: 生效日期
- `expiresAt`: 过期日期
- `status`: 状态，默认 'Draft'
- `signedAt`: 签署日期
- `signedBy`: 签署人
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### CustomerPO（客户采购订单表）
存储客户的采购订单。
- `id`: 客户PO唯一标识符
- `poNumber`: PO编号，唯一
- `projectId`: 项目ID
- `customerId`: 客户ID
- `quotationId`: 报价ID
- `items`: 项目明细（JSON）
- `totalAmount`: 总金额
- `currency`: 货币，默认 'USD'
- `baseTotalAmount`: 基准总金额
- `baseCurrency`: 基准货币，默认 'CNY'
- `exchangeRate`: 汇率，默认 7.0
- `exchangeDate`: 汇率日期
- `paymentTerms`: 付款条款
- `deliveryTerms`: 交货条款
- `incoterm`: 贸易术语
- `deliveryDate`: 交货日期
- `status`: 状态，默认 'Received'
- `attachments`: 附件（JSON）
- `notes`: 备注
- `receivedAt`: 接收时间
- `confirmedAt`: 确认时间
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### ProformaInvoice（形式发票表）
存储形式发票信息。
- `id`: 形式发票唯一标识符
- `piNumber`: PI编号，唯一
- `projectId`: 项目ID
- `customerId`: 客户ID
- `quotationId`: 报价ID
- `customerPOId`: 客户PO ID
- `items`: 项目明细（JSON）
- `totalAmount`: 总金额
- `currency`: 货币，默认 'USD'
- `baseTotalAmount`: 基准总金额
- `baseCurrency`: 基准货币，默认 'CNY'
- `exchangeRate`: 汇率，默认 7.0
- `exchangeDate`: 汇率日期
- `paymentTerms`: 付款条款
- `deliveryTerms`: 交货条款
- `incoterm`: 贸易术语
- `portOfLoading`: 起运港
- `portOfDestination`: 目的港
- `deliveryDate`: 交货日期
- `bankInfo`: 银行信息（JSON）
- `status`: 状态，默认 'Draft'
- `validUntil`: 有效期
- `sentAt`: 发送时间
- `confirmedAt`: 确认时间
- `attachments`: 附件（JSON）
- `notes`: 备注
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### SalesOrder（销售订单表）
存储销售订单信息。
- `id`: 订单唯一标识符
- `orderNumber`: 订单编号，唯一
- `projectId`: 项目ID
- `contractId`: 合同ID
- `customerId`: 客户ID
- `items`: 项目（JSON）
- `currency`: 货币，默认 'USD'
- `baseCurrency`: 基准货币，默认 'CNY'
- `exchangeRate`: 汇率，默认 7.0
- `exchangeDate`: 汇率日期
- `deliveryDate`: 交货日期
- `incoterms`: 国际贸易术语
- `status`: 状态，默认 'Pending'
- `notes`: 备注
- `createdAt`: 创建时间
- `updatedAt`: 更新时间
- `deliveredAt`: 交付时间

### 5. 采购与供应商表

#### Supplier（供应商表）
存储供应商信息。
- `id`: 供应商唯一标识符
- `name`: 供应商名称
- `country`: 国家
- `address`: 地址
- `category`: 分类
- `status`: 状态，默认 'Active'
- `rating`: 评级
- `notes`: 备注
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### SupplierContact（供应商联系人表）
存储供应商联系人信息。
- `id`: 联系人唯一标识符
- `supplierId`: 供应商ID
- `name`: 姓名
- `title`: 职位
- `email`: 邮箱
- `phone`: 电话
- `isPrimary`: 是否为主联系人
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### SupplierRating（供应商评级表）
存储供应商评级信息。
- `id`: 评级唯一标识符
- `supplierId`: 供应商ID
- `userId`: 评分人ID
- `score`: 评分（1-5分）
- `note`: 评价
- `createdAt`: 创建时间

#### PurchaseRequest（请购单表）
存储请购单信息。
- `id`: 请购单唯一标识符
- `requestId`: 请购单编号，唯一
- `projectId`: 项目ID
- `requestedBy`: 请购人ID
- `items`: 请购项目（JSON）
- `reason`: 请购原因
- `budget`: 预算
- `status`: 状态，默认 'Pending'
- `approvedBy`: 批准人ID
- `approvedAt`: 批准时间
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### PurchaseOrder（采购订单表）
存储采购订单信息。
- `id`: 采购订单唯一标识符
- `poNumber`: 采购单编号，唯一
- `projectId`: 项目ID
- `supplierId`: 供应商ID
- `salesOrderId`: 销售订单ID
- `purchaseRequestId`: 请购单ID
- `items`: 采购项目（JSON）
- `currency`: 货币，默认 'CNY'
- `baseCurrency`: 基准货币，默认 'CNY'
- `exchangeRate`: 汇率，默认 1.0
- `exchangeDate`: 汇率日期
- `deliveryDate`: 交货日期
- `terms`: 采购条款
- `status`: 状态，默认 'Pending'
- `notes`: 备注
- `createdAt`: 创建时间
- `updatedAt`: 更新时间
- `receivedAt`: 收货时间
- `receivedBy`: 收货人
- `storageLocation`: 存放位置
- `receivingPhotos`: 收货照片（JSON）
- `receivingNotes`: 收货备注
- `qcStatus`: 质检状态
- `qcCheckedAt`: 质检时间
- `qcCheckedBy`: 质检人
- `qcPassed`: 是否通过质检
- `qcIssues`: 质量问题
- `qcPhotos`: 质检照片（JSON）
- `qcAction`: 处理方式
- `qcChecklist`: 快速检查项（JSON）

#### Inspection（检验表）
存储检验信息。
- `id`: 检验唯一标识符
- `poId`: 采购订单ID
- `planDate`: 计划日期
- `criteria`: 检验标准
- `inspectorId`: 检验员ID
- `status`: 状态，默认 'Scheduled'
- `passed`: 是否通过
- `defects`: 缺陷信息（JSON）
- `createdAt`: 创建时间
- `updatedAt`: 更新时间
- `completedAt`: 完成时间

### 6. 样品管理表

#### Sample（样品表）
存储样品信息。
- `id`: 样品唯一标识符
- `sampleNumber`: 样品编号，唯一
- `projectId`: 项目ID
- `spec`: 规格
- `quantity`: 数量
- `requirement`: 要求说明
- `dueDate`: 截止日期
- `status`: 状态，默认 'Applied'
- `courier`: 快递公司
- `trackingNo`: 追踪号
- `shipDate`: 发送日期
- `receivedBy`: 签收人
- `receivedAt`: 签收日期
- `note`: 备注
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### SampleCost（样品成本表）
存储样品成本信息。
- `id`: 成本唯一标识符
- `sampleId`: 样品ID
- `type`: 成本类型
- `amount`: 金额
- `currency`: 货币，默认 'CNY'
- `baseAmount`: 基准金额
- `baseCurrency`: 基准货币，默认 'CNY'
- `exchangeRate`: 汇率，默认 1.0
- `note`: 备注
- `createdAt`: 创建时间

### 7. 财务管理表

#### Invoice（发票表）
存储发票信息。
- `id`: 发票唯一标识符
- `invoiceNumber`: 发票编号，唯一
- `type`: 类型（AR, AP）
- `projectId`: 项目ID
- `refId`: 关联ID
- `salesOrderId`: 销售订单ID
- `purchaseOrderId`: 采购订单ID
- `amount`: 金额
- `currency`: 货币，默认 'USD'
- `baseAmount`: 基准金额
- `baseCurrency`: 基准货币，默认 'CNY'
- `exchangeRate`: 汇率，默认 7.0
- `exchangeDate`: 汇率日期
- `dueDate`: 到期日期
- `status`: 状态，默认 'Draft'
- `issuedAt`: 开票时间
- `paidAt`: 付款时间
- `notes`: 备注
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### Payment（付款表）
存储付款信息。
- `id`: 付款唯一标识符
- `paymentNumber`: 付款编号，唯一
- `type`: 类型（in, out）
- `projectId`: 项目ID
- `invoiceId`: 发票ID
- `amount`: 金额
- `currency`: 货币，默认 'USD'
- `baseAmount`: 基准金额
- `baseCurrency`: 基准货币，默认 'CNY'
- `exchangeRate`: 汇率，默认 7.0
- `exchangeDate`: 汇率日期
- `exchangeDifference`: 汇兑损益
- `method`: 付款方式
- `refId`: 关联ID
- `notes`: 备注
- `settledAt`: 结算时间
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### ExchangeRate（汇率表）
存储汇率信息。
- `id`: 汇率唯一标识符
- `base`: 基础货币
- `quote`: 报价货币
- `rate`: 汇率
- `date`: 日期
- `createdAt`: 创建时间

#### ProjectCost（项目成本表）
存储项目成本信息。
- `id`: 成本唯一标识符
- `projectId`: 项目ID
- `type`: 成本类型
- `amount`: 金额
- `currency`: 货币，默认 'CNY'
- `baseAmount`: 基准金额
- `baseCurrency`: 基准货币，默认 'CNY'
- `exchangeRate`: 汇率，默认 1.0
- `description`: 描述
- `createdAt`: 创建时间

#### ProjectProfitReport（项目利润报表）
存储项目利润报告。
- `id`: 报告唯一标识符
- `projectId`: 项目ID
- `period`: 期间
- `revenue`: 收入
- `cost`: 成本
- `grossProfit`: 毛利润
- `margin`: 利润率
- `createdAt`: 创建时间

### 8. 基础数据配置表

#### Port（港口表）
存储港口信息。
- `id`: 港口唯一标识符
- `code`: 港口代码
- `name`: 港口名称
- `name_cn`: 港口中文名称
- `country`: 国家代码
- `country_cn`: 国家中文名称
- `city`: 城市
- `type`: 类型
- `isActive`: 是否激活
- `sortOrder`: 排序
- `description`: 描述
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### Incoterm（贸易术语表）
存储贸易术语信息。
- `id`: 贸易术语唯一标识符
- `code`: 代码
- `name`: 名称
- `name_cn`: 中文名称
- `description`: 描述
- `version`: 版本
- `isActive`: 是否激活
- `sortOrder`: 排序
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### ShippingMethod（运输方式表）
存储运输方式信息。
- `id`: 运输方式唯一标识符
- `code`: 代码
- `name`: 名称
- `name_cn`: 中文名称
- `type`: 类型
- `description`: 描述
- `isActive`: 是否激活
- `sortOrder`: 排序
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### PaymentTerm（付款方式表）
存储付款方式信息。
- `id`: 付款方式唯一标识符
- `code`: 代码
- `name`: 名称
- `name_cn`: 中文名称
- `type`: 类型
- `days`: 账期天数
- `description`: 描述
- `isActive`: 是否激活
- `sortOrder`: 排序
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### Product（产品表）
存储产品信息。
- `id`: 产品唯一标识符
- `partNumber`: 零件号
- `name`: 产品名称
- `name_cn`: 产品中文名称
- `description`: 描述
- `description_cn`: 中文描述
- `unit`: 单位
- `priceWithTax`: 含税价格
- `priceWithoutTax`: 不含税价格
- `weight`: 重量
- `volume`: 体积
- `hsCode`: HS编码
- `taxRefundRate`: 退税率
- `packagingInfo`: 包装信息
- `images`: 图片（JSON）
- `attachments`: 附件（JSON）
- `isActive`: 是否激活
- `notes`: 备注
- `categoryId`: 分类ID
- `defaultSupplierId`: 默认供应商ID
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### ProductCategory（产品分类表）
存储产品分类信息。
- `id`: 分类唯一标识符
- `name`: 分类名称
- `name_cn`: 分类中文名称
- `description`: 描述
- `parentId`: 父分类ID
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

### 9. 工作流与审批表

#### ApprovalFlow（审批流程表）
存储审批流程配置。
- `id`: 流程唯一标识符
- `name`: 流程名称
- `type`: 流程类型
- `description`: 描述
- `rules`: 规则（JSON）
- `levels`: 级别（JSON）
- `isActive`: 是否激活
- `isDefault`: 是否为默认流程
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### Approval（审批记录表）
存储审批记录。
- `id`: 审批唯一标识符
- `approvalNumber`: 审批单号，唯一
- `flowId`: 流程ID
- `type`: 审批类型
- `relatedId`: 关联对象ID
- `relatedType`: 关联对象类型
- `relatedData`: 关联对象数据快照（JSON）
- `amount`: 金额
- `currency`: 货币
- `requesterId`: 申请人ID
- `requesterName`: 申请人姓名
- `requestReason`: 申请原因
- `currentApproverId`: 当前审批人ID
- `currentLevel`: 当前审批层级
- `status`: 状态，默认 'Pending'
- `priority`: 优先级，默认 'Normal'
- `comments`: 评论
- `submittedAt`: 提交时间
- `approvedAt`: 批准时间
- `rejectedAt`: 拒绝时间
- `cancelledAt`: 取消时间
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### ApprovalHistory（审批历史表）
存储审批历史记录。
- `id`: 历史记录唯一标识符
- `approvalId`: 审批ID
- `level`: 审批层级
- `approverId`: 审批人ID
- `approverName`: 审批人姓名
- `action`: 操作
- `comments`: 评论
- `snapshot`: 数据快照（JSON）
- `createdAt`: 创建时间

### 10. 物流管理表

#### ShippingBooking（订舱信息表）
存储订舱信息。
- `id`: 订舱唯一标识符
- `bookingNumber`: 订舱单号，唯一
- `projectId`: 项目ID
- `piId`: 形式发票ID
- `forwarderId`: 货代ID
- `forwarderName`: 货代名称
- `shippingLineId`: 船公司ID
- `shippingLineName`: 船公司名称
- `vesselName`: 船名
- `voyageNumber`: 航次
- `portOfLoading`: 起运港
- `portOfDischarge`: 目的港
- `placeOfReceipt`: 收货地
- `placeOfDelivery`: 交货地
- `etd`: 预计离港时间
- `eta`: 预计到港时间
- `actualDeparture`: 实际离港时间
- `actualArrival`: 实际到港时间
- `cargoDescription`: 货物描述
- `totalPackages`: 总件数
- `totalGrossWeight`: 总毛重
- `totalNetWeight`: 总净重
- `totalVolume`: 总体积
- `containers`: 集装箱信息（JSON）
- `status`: 状态，默认 'Draft'
- `attachments`: 附件（JSON）
- `notes`: 备注
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### BillOfLading（提单表）
存储提单信息。
- `id`: 提单唯一标识符
- `blNumber`: 提单号，唯一
- `bookingId`: 订舱ID
- `projectId`: 项目ID
- `type`: 提单类型
- `shipper`: 托运人信息（JSON）
- `consignee`: 收货人信息（JSON）
- `notifyParty`: 通知方信息（JSON）
- `placeOfReceipt`: 收货地
- `portOfLoading`: 装货港
- `portOfDischarge`: 卸货港
- `placeOfDelivery`: 交货地
- `vesselName`: 船名
- `voyageNumber`: 航次
- `cargoDescription`: 货物描述
- `marksAndNumbers`: 唛头
- `totalPackages`: 总件数
- `packageType`: 包装类型
- `totalGrossWeight`: 总毛重
- `totalVolume`: 总体积
- `containers`: 集装箱信息（JSON）
- `freightPayable`: 运费支付方式
- `issueDate`: 签发日期
- `issuePlace`: 签发地
- `issuedBy`: 签发人
- `status`: 状态，默认 'Draft'
- `attachments`: 附件（JSON）
- `notes`: 备注
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### CommercialInvoice（商业发票表）
存储商业发票信息。
- `id`: 发票唯一标识符
- `invoiceNumber`: 发票号，唯一
- `projectId`: 项目ID
- `piId`: 形式发票ID
- `blId`: 提单ID
- `seller`: 卖方信息（JSON）
- `buyer`: 买方信息（JSON）
- `items`: 发票明细（JSON）
- `totalAmount`: 总金额
- `currency`: 货币，默认 'USD'
- `baseTotalAmount`: 基准总金额
- `baseCurrency`: 基准货币，默认 'CNY'
- `exchangeRate`: 汇率，默认 7.0
- `paymentTerms`: 付款条款
- `deliveryTerms`: 交货条款
- `incoterm`: 贸易术语
- `portOfLoading`: 起运港
- `portOfDischarge`: 目的港
- `vesselName`: 船名
- `voyageNumber`: 航次
- `issueDate`: 签发日期
- `issuePlace`: 签发地
- `issuedBy`: 签发人
- `status`: 状态，默认 'Draft'
- `attachments`: 附件（JSON）
- `notes`: 备注
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

### 11. 财务核销与利润管理表

#### PaymentReconciliation（收付款核销记录表）
存储收付款核销记录。
- `id`: 核销记录唯一标识符
- `projectId`: 项目ID
- `paymentInId`: 收款记录ID
- `invoiceId`: 发票ID
- `paymentOutId`: 付款记录ID
- `purchaseOrderId`: 采购订单ID
- `amount`: 核销金额
- `currency`: 货币，默认 'CNY'
- `status`: 核销状态，默认 'Reconciled'
- `difference`: 差异金额
- `differenceReason`: 差异原因
- `reconciledBy`: 核销人ID
- `reconciledAt`: 核销时间
- `notes`: 备注
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### ProjectProfitDetail（项目利润详细核算表）
存储项目利润详细核算。
- `id`: 利润核算唯一标识符
- `projectId`: 项目ID
- `totalRevenue`: 总收入
- `revenue`: 收入明细（JSON）
- `totalCost`: 总成本
- `costs`: 成本明细（JSON）
- `sampleCost`: 样品成本
- `purchaseCost`: 采购成本
- `shippingCost`: 物流成本
- `customsCost`: 报关成本
- `otherCost`: 其他成本
- `grossProfit`: 毛利润
- `netProfit`: 净利润
- `profitMargin`: 利润率
- `exchangeGainLoss`: 汇兑损益
- `baseCurrency`: 核算货币，默认 'CNY'
- `calculatedAt`: 核算时间
- `calculatedBy`: 核算人
- `status`: 状态，默认 'Draft'
- `notes`: 备注
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

### 12. 异常处理表

#### Exception（异常记录表）
存储异常记录。
- `id`: 异常记录唯一标识符
- `exceptionNumber`: 异常单号，唯一
- `projectId`: 项目ID
- `type`: 异常类型
- `severity`: 严重程度
- `sourceType`: 异常来源类型
- `sourceId`: 异常来源ID
- `title`: 异常标题
- `description`: 详细描述
- `responsibleParty`: 责任方
- `status`: 状态，默认 'Open'
- `assignedTo`: 处理人ID
- `solution`: 解决方案
- `actionTaken`: 已采取的行动
- `impact`: 影响（JSON）
- `occurredAt`: 发生时间
- `resolvedAt`: 解决时间
- `closedAt`: 关闭时间
- `priority`: 优先级，默认 'Normal'
- `dueDate`: 截止日期
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### ExceptionHistory（异常处理历史表）
存储异常处理历史。
- `id`: 历史记录唯一标识符
- `exceptionId`: 异常ID
- `action`: 操作
- `from`: 原状态
- `to`: 新状态
- `performedBy`: 执行人ID
- `comments`: 评论
- `createdAt`: 创建时间

### 13. RFQ 邮件跟踪管理表

#### RFQRecord（RFQ发送记录表）
存储RFQ发送记录。
- `id`: RFQ记录唯一标识符
- `projectId`: 项目ID
- `rfqNumber`: RFQ编号，唯一
- `sentBy`: 发送人ID
- `sentAt`: 发送时间
- `items`: 询价产品列表快照（JSON）
- `documents`: 附件文档列表快照（JSON）
- `currency`: 货币，默认 'USD'
- `incoterm`: 贸易术语
- `portOfLoading`: 起运港
- `portOfDestination`: 目的港
- `status`: 状态，默认 'Sent'
- `notes`: 备注
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### RFQSupplierRecord（RFQ供应商记录表）
存储RFQ供应商记录。
- `id`: 供应商记录唯一标识符
- `rfqId`: RFQ ID
- `supplierId`: 供应商ID
- `sendStatus`: 发送状态，默认 'Pending'
- `sendError`: 发送错误
- `sentAt`: 发送时间
- `replyStatus`: 回复状态，默认 'NoReply'
- `repliedAt`: 回复时间
- `replyContent`: 回复内容
- `replyAttachments`: 回复附件（JSON）
- `quotation`: 供应商报价（JSON）
- `notes`: 备注
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

### 14. 产品供应商关联表

#### ProductSupplier（产品供应商关联表）
管理产品与供应商的关系及报价信息。
- `id`: 关联记录唯一标识符
- `productId`: 产品ID
- `supplierId`: 供应商ID
- `supplierPartNumber`: 供应商产品编号
- `unitPrice`: 单价
- `currency`: 货币，默认 'CNY'
- `moq`: 最小起订量
- `leadTime`: 交货期
- `taxRate`: 税率
- `priority`: 优先级
- `isPreferred`: 是否首选供应商
- `isActive`: 是否有效
- `lastQuotedAt`: 最后报价日期
- `quotationRef`: 报价单号/参考号
- `notes`: 备注
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

### 15. 系统配置表

#### SystemSetting（系统配置表）
存储系统级别的配置项。
- `id`: 配置项唯一标识符
- `key`: 配置键
- `value`: 配置值
- `category`: 配置类别
- `description`: 配置说明
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

#### UserSetting（用户配置表）
存储用户级别的个人配置。
- `id`: 配置项唯一标识符
- `userId`: 用户ID
- `smtpHost`: SMTP服务器地址
- `smtpPort`: SMTP端口
- `smtpUser`: SMTP用户名
- `smtpPass`: SMTP密码
- `smtpFrom`: 发件人邮箱
- `smtpSecure`: 是否使用SSL
- `rfqEmailCompanyName`: RFQ邮件公司名称
- `rfqEmailSubject`: RFQ邮件主题
- `rfqEmailGreeting`: RFQ邮件问候语
- `rfqEmailIntro`: RFQ邮件开场白
- `rfqEmailClosing`: RFQ邮件结束语
- `rfqEmailSignature`: RFQ邮件签名
- `rfqEmailFooter`: RFQ邮件页脚
- `language`: 语言
- `timezone`: 时区
- `currency`: 货币
- `theme`: 主题
- `emailNotifications`: 邮件通知
- `pushNotifications`: 推送通知
- `createdAt`: 创建时间
- `updatedAt`: 更新时间

## 索引说明

为了提高查询性能，已在以下常用字段上创建了索引：

- Customer.ownerId
- Project.customerId, Project.ownerId, Project.status
- Quotation.projectId, Quotation.customerId
- Invoice.projectId, Invoice.salesOrderId, Invoice.purchaseOrderId, Invoice.status
- Payment.projectId, Payment.invoiceId
- Task.projectId, Task.assignedTo
- PurchaseOrder.projectId, PurchaseOrder.supplierId, PurchaseOrder.salesOrderId, PurchaseOrder.status
- Notification.userId, Notification.isRead
- Approval.requesterId, Approval.currentApproverId, Approval.status

## 外键关系说明

数据库中的外键关系已正确设置，以确保数据的完整性和一致性。例如：

- Project.customerId -> Customer.id
- Project.ownerId -> User.id
- Quotation.projectId -> Project.id
- Invoice.projectId -> Project.id
- PurchaseOrder.projectId -> Project.id
- PurchaseOrder.supplierId -> Supplier.id
- Task.projectId -> Project.id

等等，具体外键约束请参见建表语句中的 FOREIGN KEY 定义。

## 特殊字段说明

1. JSONB 字段：用于存储复杂的结构化数据，如报价明细、合同双方信息、文件附件等
2. 货币字段：系统支持多货币，包含原始货币金额和基准货币（人民币）金额
3. 时间戳字段：使用 TIMESTAMP WITH TIME ZONE 以支持不同时区

## 注意事项

1. 本数据库设计支持多语言和多时区
2. 所有货币计算都以人民币为基准
3. 系统支持完整的工作流和审批流程
4. 数据库设计考虑了外贸业务的特殊需求（如贸易术语、港口信息等）