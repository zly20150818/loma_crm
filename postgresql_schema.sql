-- PostgreSQL Database Schema for Foreign Trade Management System
-- Generated from Prisma schema

-- This file contains the PostgreSQL-compatible SQL statements to create the database schema
-- for the foreign trade management system based on the Prisma schema definition.

-- The schema includes tables for users, customers, projects, sales, procurement, logistics,
-- finance, products, workflows, approvals, and other business entities.

-- Note: This schema uses SERIAL for auto-incrementing primary keys and UUID for GUID-like identifiers.
-- Some JSON fields are used to store complex data structures as defined in the Prisma schema.

-- Enable UUID extension if not already enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- System and User Management

-- User table
CREATE TABLE "User" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  email TEXT UNIQUE NOT NULL,
  password TEXT NOT NULL,
  "firstName" TEXT NOT NULL,
  "lastName" TEXT NOT NULL,
  company TEXT,
  role TEXT DEFAULT 'User',
  avatar TEXT,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "isActive" BOOLEAN DEFAULT TRUE
);

-- Role table
CREATE TABLE "Role" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT UNIQUE NOT NULL,
  description TEXT,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- Permission table
CREATE TABLE "Permission" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT UNIQUE NOT NULL,
  description TEXT,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- RolePermission table (many-to-many relationship between Role and Permission)
CREATE TABLE "RolePermission" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "roleId" TEXT NOT NULL,
  "permissionId" TEXT NOT NULL,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("roleId") REFERENCES "Role"(id),
  FOREIGN KEY ("permissionId") REFERENCES "Permission"(id)
);

-- Session table
CREATE TABLE "Session" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "userId" TEXT NOT NULL,
  token TEXT UNIQUE NOT NULL,
  "expiresAt" TIMESTAMP WITHOUT TIME ZONE NOT NULL,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("userId") REFERENCES "User"(id)
);

-- AuditLog table
CREATE TABLE "AuditLog" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "userId" TEXT,
  operation TEXT, -- CREATE, UPDATE, DELETE, READ
  "entityType" TEXT, -- User, Project, Customer, etc.
  "entityId" TEXT,
  before JSONB, -- JSON of previous state
  after JSONB, -- JSON of new state
  "timestamp" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "ipAddress" TEXT,
  "userAgent" TEXT,
  FOREIGN KEY ("userId") REFERENCES "User"(id)
);

-- Customer and Contact Management

-- Customer table
CREATE TABLE "Customer" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL, -- 公司名称/简称
  "companyFullName" TEXT, -- 公司全称
  email TEXT,
  phone TEXT,
  country TEXT,
  address TEXT,
  "creditLevel" TEXT, -- 信用等级：AA, A, B, C
  "taxId" TEXT, -- 税号
  currency TEXT DEFAULT 'USD', -- 货币类型
  language TEXT DEFAULT 'en', -- 语言
  "ndaUrl" TEXT, -- NDA文件URL
  "companyLogo" TEXT, -- 公司Logo URL
  segment TEXT, -- Potential, Lead, Customer, VIP
  grade TEXT, -- A, B, C, D (保留用于向后兼容，实际使用 creditLevel)
  "ownerId" TEXT,
  tags TEXT[], -- 标签
  status TEXT DEFAULT 'Active',
  notes TEXT,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("ownerId") REFERENCES "User"(id)
);

-- Contact table
CREATE TABLE "Contact" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "customerId" TEXT NOT NULL,
  name TEXT NOT NULL,
  title TEXT,
  email TEXT,
  phone TEXT,
  wechat TEXT,
  "isPrimary" BOOLEAN DEFAULT FALSE,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("customerId") REFERENCES "Customer"(id)
);

-- Lead table (潜在客户)
CREATE TABLE "Lead" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL, -- 联系人姓名
  company TEXT NOT NULL, -- 公司名称
  title TEXT, -- 职位
  email TEXT,
  phone TEXT,
  source TEXT, -- 来源：Website, Referral, Cold Call, Social Media, Event, Other
  status TEXT DEFAULT 'New', -- New, Qualified, Proposal, Negotiation, Closed Won, Closed Lost
  priority TEXT DEFAULT 'Medium', -- High, Medium, Low
  "estimatedValue" REAL, -- 预估价值
  "ownerId" TEXT NOT NULL, -- 负责人
  notes TEXT, -- 备注
  "lastContactedAt" TIMESTAMP WITHOUT TIME ZONE, -- 最后联系时间
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("ownerId") REFERENCES "User"(id)
);

-- CommunicationLog table
CREATE TABLE "CommunicationLog" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "customerId" TEXT NOT NULL,
  channel TEXT NOT NULL, -- email, phone, meeting, other
  content TEXT NOT NULL,
  "timestamp" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "createdBy" TEXT,
  FOREIGN KEY ("customerId") REFERENCES "Customer"(id),
  FOREIGN KEY ("createdBy") REFERENCES "User"(id)
);

-- Project and Workflow Management

-- Project table
CREATE TABLE "Project" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(), -- 在实际实现中，这将被格式化为类似 PROJ-2025-001 的形式
  "projectNumber" TEXT UNIQUE NOT NULL, -- 自动生成的项目编号
  name TEXT NOT NULL,
  description TEXT,
  "customerId" TEXT NOT NULL,
  "ownerId" TEXT NOT NULL,
  "leadId" TEXT, -- 可选的线索ID，项目可能从线索转化而来
  "projectType" TEXT DEFAULT 'Customized', -- Standard(标准品), Customized(定制品), Repeat(老客户复购)
  "stageFlow" TEXT, -- JSON格式存储该项目的阶段流程
  "targetMargin" REAL, -- 目标利润率
  
  -- 预算（统一以人民币计）
  budget REAL, -- 预算
  "budgetCurrency" TEXT DEFAULT 'CNY', -- 预算货币，统一为人民币
  "estimatedValue" REAL, -- 预估销售额（客户货币）
  currency TEXT DEFAULT 'USD', -- 客户货币
  
  "startDate" TIMESTAMP WITHOUT TIME ZONE,
  "endDate" TIMESTAMP WITHOUT TIME ZONE,
  status TEXT DEFAULT 'Active', -- Active, Completed, Cancelled, OnHold
  stage TEXT DEFAULT 'Prospecting', -- Prospecting, Sample, Quotation, Contract, Order, Delivery, Completed
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  FOREIGN KEY ("customerId") REFERENCES "Customer"(id),
  FOREIGN KEY ("ownerId") REFERENCES "User"(id),
  FOREIGN KEY ("leadId") REFERENCES "Lead"(id)
);

-- WorkflowDefinition table
CREATE TABLE "WorkflowDefinition" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  version TEXT DEFAULT '1.0',
  description TEXT,
  "jsonSchema" JSONB NOT NULL, -- 工作流定义JSON
  nodes JSONB[], -- 节点定义
  edges JSONB[], -- 边定义
  "isActive" BOOLEAN DEFAULT TRUE,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- WorkflowInstance table
CREATE TABLE "WorkflowInstance" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "definitionId" TEXT NOT NULL,
  "projectId" TEXT NOT NULL,
  status TEXT DEFAULT 'Active', -- Active, Completed, Cancelled
  "currentContext" JSONB,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "completedAt" TIMESTAMP WITHOUT TIME ZONE,
  FOREIGN KEY ("definitionId") REFERENCES "WorkflowDefinition"(id),
  FOREIGN KEY ("projectId") REFERENCES "Project"(id)
);

-- WorkflowNodeInstance table
CREATE TABLE "WorkflowNodeInstance" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "instanceId" TEXT NOT NULL,
  "nodeId" TEXT NOT NULL, -- 对应定义中的节点ID
  status TEXT DEFAULT 'Pending', -- Pending, InProgress, Completed, Rejected
  "assignedTo" TEXT,
  "completedAt" TIMESTAMP WITHOUT TIME ZONE,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("instanceId") REFERENCES "WorkflowInstance"(id),
  FOREIGN KEY ("assignedTo") REFERENCES "User"(id)
);

-- WorkflowAction table
CREATE TABLE "WorkflowAction" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "instanceId" TEXT NOT NULL,
  "nodeId" TEXT NOT NULL,
  action TEXT NOT NULL, -- complete, reject, assign, skip
  "performedBy" TEXT NOT NULL,
  payload JSONB,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("instanceId") REFERENCES "WorkflowInstance"(id),
  FOREIGN KEY ("performedBy") REFERENCES "User"(id)
);

-- ProjectDocument table
CREATE TABLE "ProjectDocument" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "projectId" TEXT NOT NULL,
  name TEXT NOT NULL,
  path TEXT NOT NULL, -- 文件路径
  size INTEGER NOT NULL, -- 文件大小（字节）
  type TEXT NOT NULL, -- 文件类型（扩展名：pdf, docx, xlsx等）
  
  -- 增强的分类管理
  category TEXT DEFAULT 'Other', -- Requirements, Design, Business, Quality, Logistics, Communication, Other
  tags TEXT[] DEFAULT '{}', -- 标签数组，支持多标签
  
  -- 版本控制
  version TEXT DEFAULT '1.0', -- 文档版本号
  "parentId" TEXT, -- 父文档ID（用于版本链）
  "isLatest" BOOLEAN DEFAULT TRUE, -- 是否为最新版本
  
  -- 文档属性
  description TEXT, -- 文档描述
  visibility TEXT DEFAULT 'Project', -- Project, Customer, Internal, Public
  status TEXT DEFAULT 'Active', -- Active, Archived, Deleted
  
  -- 元数据
  "uploadedBy" TEXT NOT NULL,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "archivedAt" TIMESTAMP WITHOUT TIME ZONE, -- 归档时间
  
  FOREIGN KEY ("projectId") REFERENCES "Project"(id) ON DELETE CASCADE,
  FOREIGN KEY ("uploadedBy") REFERENCES "User"(id),
  FOREIGN KEY ("parentId") REFERENCES "ProjectDocument"(id) ON DELETE SET NULL
);

-- Milestone table
CREATE TABLE "Milestone" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "projectId" TEXT NOT NULL,
  name TEXT NOT NULL,
  description TEXT,
  "plannedAt" TIMESTAMP WITHOUT TIME ZONE NOT NULL,
  "actualAt" TIMESTAMP WITHOUT TIME ZONE,
  status TEXT DEFAULT 'Pending', -- Pending, InProgress, Completed, Delayed
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("projectId") REFERENCES "Project"(id)
);

-- Sales Management (Quotation/Contract/Order)

-- Quotation table
CREATE TABLE "Quotation" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "quotationNumber" TEXT UNIQUE NOT NULL, -- 报价单编号
  "projectId" TEXT NOT NULL,
  "customerId" TEXT NOT NULL,
  
  -- 客户货币（报价时使用的货币）
  currency TEXT DEFAULT 'USD', -- 货币类型
  
  -- 基准货币（内部核算用人民币）
  "baseCurrency" TEXT DEFAULT 'CNY', -- 基准货币，统一为人民币
  "exchangeRate" REAL DEFAULT 7.0, -- 报价时汇率
  "exchangeDate" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(), -- 汇率日期
  
  -- 贸易条款和物流信息
  incoterm TEXT, -- FOB, CIF, EXW等贸易条款
  "portOfLoading" TEXT, -- 起运港
  "portOfDestination" TEXT, -- 目的港
  "shippingMethod" TEXT, -- 运输方式: Sea, Air, Express, Rail, Road
  
  "validUntil" TIMESTAMP WITHOUT TIME ZONE NOT NULL, -- 有效期
  status TEXT DEFAULT 'Draft', -- Draft, Sent, Accepted, Rejected, Expired
  version TEXT DEFAULT '1.0',
  notes TEXT,
  terms TEXT,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "acceptedAt" TIMESTAMP WITHOUT TIME ZONE,
  "sentAt" TIMESTAMP WITHOUT TIME ZONE,
  "rejectedAt" TIMESTAMP WITHOUT TIME ZONE,
  
  FOREIGN KEY ("projectId") REFERENCES "Project"(id),
  FOREIGN KEY ("customerId") REFERENCES "Customer"(id)
);

-- QuotationItem table
CREATE TABLE "QuotationItem" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "quotationId" TEXT NOT NULL,
  "partNumber" TEXT NOT NULL,
  description TEXT NOT NULL,
  quantity REAL NOT NULL,
  
  -- 客户货币单价
  "unitPrice" REAL NOT NULL,
  
  -- 基准货币单价（人民币）
  "baseUnitPrice" REAL NOT NULL,
  
  "taxRate" REAL DEFAULT 0.0,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  FOREIGN KEY ("quotationId") REFERENCES "Quotation"(id)
);

-- Contract table
CREATE TABLE "Contract" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "contractNumber" TEXT UNIQUE NOT NULL, -- 合同编号
  "projectId" TEXT NOT NULL,
  "quotationId" TEXT,
  "piId" TEXT, -- 关联形式发票
  "customerId" TEXT,
  title TEXT NOT NULL,
  description TEXT,
  parties JSONB NOT NULL, -- 合同双方信息
  terms TEXT NOT NULL, -- 合同条款
  
  -- 合同金额（客户货币）
  "totalValue" REAL,
  currency TEXT DEFAULT 'USD',
  
  -- 合同金额（基准货币 - 人民币）
  "baseTotalValue" REAL,
  "baseCurrency" TEXT DEFAULT 'CNY',
  "exchangeRate" REAL DEFAULT 7.0,
  "exchangeDate" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  "effectiveAt" TIMESTAMP WITHOUT TIME ZONE NOT NULL, -- 生效日期
  "expiresAt" TIMESTAMP WITHOUT TIME ZONE,
  status TEXT DEFAULT 'Draft', -- Draft, Pending, Signed, Active, Expired, Terminated
  "signedAt" TIMESTAMP WITHOUT TIME ZONE,
  "signedBy" TEXT,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  FOREIGN KEY ("projectId") REFERENCES "Project"(id),
  FOREIGN KEY ("quotationId") REFERENCES "Quotation"(id),
  FOREIGN KEY ("piId") REFERENCES "ProformaInvoice"(id),
  FOREIGN KEY ("customerId") REFERENCES "Customer"(id)
);

-- CustomerPO table (客户采购订单)
CREATE TABLE "CustomerPO" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "poNumber" TEXT UNIQUE NOT NULL, -- 客户PO编号
  "projectId" TEXT, -- 关联项目
  "customerId" TEXT NOT NULL, -- 客户ID
  "quotationId" TEXT, -- 关联报价单
  
  -- PO明细（JSON格式）
  items JSONB NOT NULL, -- [{ partNumber, description, quantity, unitPrice, amount }]
  
  -- 客户货币金额
  "totalAmount" REAL NOT NULL,
  currency TEXT DEFAULT 'USD',
  
  -- 基准货币金额（人民币）
  "baseTotalAmount" REAL NOT NULL,
  "baseCurrency" TEXT DEFAULT 'CNY',
  "exchangeRate" REAL DEFAULT 7.0,
  "exchangeDate" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  -- 交易条款
  "paymentTerms" TEXT, -- 付款条款
  "deliveryTerms" TEXT, -- 交货条款
  incoterm TEXT, -- 贸易术语
  "deliveryDate" TIMESTAMP WITHOUT TIME ZONE, -- 交货日期
  
  -- PO状态
  status TEXT DEFAULT 'Received', -- Received, Confirmed, Processing, Completed, Cancelled
  
  -- 附件和备注
  attachments JSONB, -- PO文件附件 URLs
  notes TEXT, -- 备注
  
  -- 时间戳
  "receivedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(), -- PO接收时间
  "confirmedAt" TIMESTAMP WITHOUT TIME ZONE, -- PO确认时间
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  -- 关系
  FOREIGN KEY ("projectId") REFERENCES "Project"(id),
  FOREIGN KEY ("customerId") REFERENCES "Customer"(id),
  FOREIGN KEY ("quotationId") REFERENCES "Quotation"(id)
);

-- ProformaInvoice table (形式发票)
CREATE TABLE "ProformaInvoice" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "piNumber" TEXT UNIQUE NOT NULL, -- PI编号
  "projectId" TEXT, -- 关联项目
  "customerId" TEXT NOT NULL, -- 客户ID
  "quotationId" TEXT, -- 关联报价单
  "customerPOId" TEXT, -- 关联客户PO
  
  -- PI明细（JSON格式）
  items JSONB NOT NULL, -- [{ partNumber, description, quantity, unitPrice, amount }]
  
  -- 客户货币金额
  "totalAmount" REAL NOT NULL,
  currency TEXT DEFAULT 'USD',
  
  -- 基准货币金额（人民币）
  "baseTotalAmount" REAL NOT NULL,
  "baseCurrency" TEXT DEFAULT 'CNY',
  "exchangeRate" REAL DEFAULT 7.0,
  "exchangeDate" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  -- 交易条款
  "paymentTerms" TEXT, -- 付款条款：如 "30% T/T in advance, 70% before shipment"
  "deliveryTerms" TEXT, -- 交货条款
  incoterm TEXT, -- 贸易术语：FOB, CIF, EXW等
  "portOfLoading" TEXT, -- 起运港
  "portOfDestination" TEXT, -- 目的港
  "deliveryDate" TIMESTAMP WITHOUT TIME ZONE, -- 预计交货日期
  
  -- 银行信息（用于付款）
  "bankInfo" JSONB, -- { bankName, accountName, accountNumber, swiftCode, address }
  
  -- PI状态和时间
  status TEXT DEFAULT 'Draft', -- Draft, Sent, Confirmed, Paid, Cancelled, Expired
  "validUntil" TIMESTAMP WITHOUT TIME ZONE NOT NULL, -- 有效期
  "sentAt" TIMESTAMP WITHOUT TIME ZONE, -- 发送时间
  "confirmedAt" TIMESTAMP WITHOUT TIME ZONE, -- 客户确认时间
  
  -- 附件和备注
  attachments JSONB, -- PI文件附件 URLs
  notes TEXT, -- 备注
  
  -- 时间戳
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  -- 关系
  FOREIGN KEY ("projectId") REFERENCES "Project"(id),
  FOREIGN KEY ("customerId") REFERENCES "Customer"(id),
  FOREIGN KEY ("quotationId") REFERENCES "Quotation"(id),
  FOREIGN KEY ("customerPOId") REFERENCES "CustomerPO"(id)
);

-- SalesOrder table
CREATE TABLE "SalesOrder" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "orderNumber" TEXT UNIQUE NOT NULL, -- 订单编号
  "projectId" TEXT NOT NULL,
  "contractId" TEXT NOT NULL,
  "customerId" TEXT,
  
  -- 订单项目 (JSON格式，每个item包含baseAmount)
  items JSONB NOT NULL,
  
  -- 客户货币
  currency TEXT DEFAULT 'USD',
  
  -- 基准货币（人民币）
  "baseCurrency" TEXT DEFAULT 'CNY',
  "exchangeRate" REAL DEFAULT 7.0,
  "exchangeDate" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  "deliveryDate" TIMESTAMP WITHOUT TIME ZONE,
  incoterms TEXT, -- 国际贸易术语
  status TEXT DEFAULT 'Pending', -- Pending, Confirmed, Processing, Shipped, Delivered, Cancelled
  notes TEXT,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "deliveredAt" TIMESTAMP WITHOUT TIME ZONE,
  
  FOREIGN KEY ("projectId") REFERENCES "Project"(id),
  FOREIGN KEY ("contractId") REFERENCES "Contract"(id),
  FOREIGN KEY ("customerId") REFERENCES "Customer"(id)
);

-- Procurement and Supplier Management

-- Supplier table
CREATE TABLE "Supplier" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  country TEXT,
  address TEXT,
  category TEXT, -- 供应商分类
  status TEXT DEFAULT 'Active', -- Active, Inactive, Blacklisted
  rating REAL DEFAULT 0.0, -- 评级 (0-5)
  notes TEXT,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- SupplierContact table
CREATE TABLE "SupplierContact" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "supplierId" TEXT NOT NULL,
  name TEXT NOT NULL,
  title TEXT,
  email TEXT,
  phone TEXT,
  "isPrimary" BOOLEAN DEFAULT FALSE,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("supplierId") REFERENCES "Supplier"(id)
);

-- SupplierRating table
CREATE TABLE "SupplierRating" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "supplierId" TEXT NOT NULL,
  "userId" TEXT NOT NULL,
  score REAL NOT NULL, -- 1-5 评分
  note TEXT,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("supplierId") REFERENCES "Supplier"(id),
  FOREIGN KEY ("userId") REFERENCES "User"(id)
);

-- PurchaseRequest table
CREATE TABLE "PurchaseRequest" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "requestId" TEXT UNIQUE NOT NULL, -- 请购单编号
  "projectId" TEXT NOT NULL,
  "requestedBy" TEXT NOT NULL,
  items JSONB NOT NULL, -- 请购项目 (JSON格式)
  reason TEXT NOT NULL, -- 请购原因
  budget REAL,
  status TEXT DEFAULT 'Pending', -- Pending, Approved, Rejected, Processed
  "approvedBy" TEXT,
  "approvedAt" TIMESTAMP WITHOUT TIME ZONE,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  FOREIGN KEY ("projectId") REFERENCES "Project"(id),
  FOREIGN KEY ("requestedBy") REFERENCES "User"(id),
  FOREIGN KEY ("approvedBy") REFERENCES "User"(id) ON DELETE SET NULL
);

-- PurchaseOrder table
CREATE TABLE "PurchaseOrder" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "poNumber" TEXT UNIQUE NOT NULL, -- 采购单编号
  "projectId" TEXT NOT NULL,
  "supplierId" TEXT NOT NULL,
  "salesOrderId" TEXT,
  "purchaseRequestId" TEXT,
  
  -- 采购项目 (JSON格式，每个item包含baseAmount)
  items JSONB NOT NULL,
  
  -- 供应商货币（采购时使用的货币，通常是CNY或外币）
  currency TEXT DEFAULT 'CNY',
  
  -- 基准货币（人民币）- 如果采购就是CNY，则和currency一致
  "baseCurrency" TEXT DEFAULT 'CNY',
  "exchangeRate" REAL DEFAULT 1.0, -- 如果是CNY采购则为1.0
  "exchangeDate" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  "deliveryDate" TIMESTAMP WITHOUT TIME ZONE,
  terms TEXT, -- 采购条款
  status TEXT DEFAULT 'Pending', -- Pending, Confirmed, Processing, Shipped, Received, Completed, Cancelled
  notes TEXT,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  -- 收货信息
  "receivedAt" TIMESTAMP WITHOUT TIME ZONE,
  "receivedBy" TEXT, -- 收货人
  "storageLocation" TEXT, -- 存放位置（简单文本）
  "receivingPhotos" JSONB, -- 收货照片 URLs
  "receivingNotes" TEXT, -- 收货备注
  
  -- 质检信息
  "qcStatus" TEXT, -- passed, failed, partial, pending
  "qcCheckedAt" TIMESTAMP WITHOUT TIME ZONE, -- 质检时间
  "qcCheckedBy" TEXT, -- 质检人
  "qcPassed" BOOLEAN, -- 是否通过
  "qcIssues" TEXT, -- 质量问题描述
  "qcPhotos" JSONB, -- 质检照片
  "qcAction" TEXT, -- 处理方式: return, replace, discount, accept_as_is
  "qcChecklist" JSONB, -- 快速检查项 { quantity, packaging, appearance, specification }
  
  FOREIGN KEY ("projectId") REFERENCES "Project"(id),
  FOREIGN KEY ("supplierId") REFERENCES "Supplier"(id),
  FOREIGN KEY ("salesOrderId") REFERENCES "SalesOrder"(id),
  FOREIGN KEY ("purchaseRequestId") REFERENCES "PurchaseRequest"(id)
);

-- Inspection table
CREATE TABLE "Inspection" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "poId" TEXT NOT NULL,
  "planDate" TIMESTAMP WITHOUT TIME ZONE NOT NULL,
  criteria TEXT NOT NULL, -- 检验标准
  "inspectorId" TEXT NOT NULL,
  status TEXT DEFAULT 'Scheduled', -- Scheduled, InProgress, Passed, Failed, Completed
  passed BOOLEAN,
  defects JSONB, -- 缺陷信息 (JSON格式)
  attachments TEXT[], -- 附件
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "completedAt" TIMESTAMP WITHOUT TIME ZONE,
  
  FOREIGN KEY ("poId") REFERENCES "PurchaseOrder"(id),
  FOREIGN KEY ("inspectorId") REFERENCES "User"(id)
);

-- Sample Management

-- Sample table
CREATE TABLE "Sample" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "sampleNumber" TEXT UNIQUE NOT NULL, -- 样品编号
  "projectId" TEXT NOT NULL,
  spec TEXT NOT NULL, -- 规格
  quantity REAL NOT NULL, -- 数量
  requirement TEXT, -- 要求说明
  "dueDate" TIMESTAMP WITHOUT TIME ZONE, -- 截止日期
  status TEXT DEFAULT 'Applied', -- Applied, Making, Sent, Testing, Feedback, Completed, Cancelled
  courier TEXT, -- 快递公司
  "trackingNo" TEXT, -- 追踪号
  "shipDate" TIMESTAMP WITHOUT TIME ZONE, -- 发送日期
  "receivedBy" TEXT, -- 签收人
  "receivedAt" TIMESTAMP WITHOUT TIME ZONE, -- 签收日期
  note TEXT,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  FOREIGN KEY ("projectId") REFERENCES "Project"(id)
);

-- SampleCost table
CREATE TABLE "SampleCost" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "sampleId" TEXT NOT NULL,
  type TEXT NOT NULL, -- make, ship, duty, other
  
  -- 原始货币（如果是外币支付）
  amount REAL NOT NULL,
  currency TEXT DEFAULT 'CNY', -- 改为默认CNY
  
  -- 基准货币（人民币）- 统一为人民币核算
  "baseAmount" REAL NOT NULL,
  "baseCurrency" TEXT DEFAULT 'CNY',
  "exchangeRate" REAL DEFAULT 1.0, -- 如果是CNY则为1.0
  
  note TEXT,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  FOREIGN KEY ("sampleId") REFERENCES "Sample"(id)
);

-- Financial Management

-- Invoice table
CREATE TABLE "Invoice" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "invoiceNumber" TEXT UNIQUE NOT NULL, -- 发票编号
  type TEXT NOT NULL, -- AR (应收账款), AP (应付账款)
  "projectId" TEXT NOT NULL,
  "refId" TEXT, -- 关联ID (如订单ID, 采购单ID)
  "salesOrderId" TEXT,
  "purchaseOrderId" TEXT,
  
  -- 发票货币金额
  amount REAL NOT NULL,
  currency TEXT DEFAULT 'USD',
  
  -- 基准货币金额（人民币）
  "baseAmount" REAL NOT NULL,
  "baseCurrency" TEXT DEFAULT 'CNY',
  "exchangeRate" REAL DEFAULT 7.0,
  "exchangeDate" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  "dueDate" TIMESTAMP WITHOUT TIME ZONE NOT NULL,
  status TEXT DEFAULT 'Draft', -- Draft, Sent, Paid, Overdue, Cancelled
  "issuedAt" TIMESTAMP WITHOUT TIME ZONE,
  "paidAt" TIMESTAMP WITHOUT TIME ZONE,
  notes TEXT,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  FOREIGN KEY ("projectId") REFERENCES "Project"(id),
  FOREIGN KEY ("salesOrderId") REFERENCES "SalesOrder"(id),
  FOREIGN KEY ("purchaseOrderId") REFERENCES "PurchaseOrder"(id)
);

-- Payment table
CREATE TABLE "Payment" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "paymentNumber" TEXT UNIQUE NOT NULL, -- 付款编号
  type TEXT NOT NULL, -- in (收入), out (支出)
  "projectId" TEXT NOT NULL,
  "invoiceId" TEXT,
  
  -- 付款货币金额
  amount REAL NOT NULL,
  currency TEXT DEFAULT 'USD',
  
  -- 基准货币金额（人民币）
  "baseAmount" REAL NOT NULL,
  "baseCurrency" TEXT DEFAULT 'CNY',
  "exchangeRate" REAL DEFAULT 7.0, -- 实际收/付款时的汇率
  "exchangeDate" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  -- 汇兑损益（如果有）- 付款汇率与发票汇率的差异
  "exchangeDifference" REAL DEFAULT 0.0, -- 正数为收益，负数为损失
  
  method TEXT NOT NULL, -- payment method
  "refId" TEXT, -- 关联ID
  notes TEXT,
  "settledAt" TIMESTAMP WITHOUT TIME ZONE,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  FOREIGN KEY ("projectId") REFERENCES "Project"(id),
  FOREIGN KEY ("invoiceId") REFERENCES "Invoice"(id)
);

-- ExchangeRate table
CREATE TABLE "ExchangeRate" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  base TEXT NOT NULL, -- 基础货币
  quote TEXT NOT NULL, -- 报价货币
  rate REAL NOT NULL, -- 汇率
  date TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  UNIQUE(base, quote, date)
);

-- ProjectCost table
CREATE TABLE "ProjectCost" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "projectId" TEXT NOT NULL,
  type TEXT NOT NULL, -- sample, purchase, freight, duty, other
  
  -- 原始货币金额
  amount REAL NOT NULL,
  currency TEXT DEFAULT 'CNY', -- 改为默认CNY
  
  -- 基准货币金额（人民币）
  "baseAmount" REAL NOT NULL,
  "baseCurrency" TEXT DEFAULT 'CNY',
  "exchangeRate" REAL DEFAULT 1.0,
  
  description TEXT,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  FOREIGN KEY ("projectId") REFERENCES "Project"(id)
);

-- ProjectProfitReport table
CREATE TABLE "ProjectProfitReport" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "projectId" TEXT NOT NULL,
  period TEXT NOT NULL, -- 期间 (如 2025-01)
  revenue REAL NOT NULL, -- 收入
  cost REAL NOT NULL, -- 成本
  "grossProfit" REAL NOT NULL, -- 毛利润
  margin REAL NOT NULL, -- 利润率
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  FOREIGN KEY ("projectId") REFERENCES "Project"(id)
);

-- Generic Models and Task Management

-- File table
CREATE TABLE "File" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  path TEXT NOT NULL, -- 文件路径
  size INTEGER NOT NULL, -- 文件大小（字节）
  type TEXT NOT NULL, -- 文件类型
  tags TEXT[], -- 标签
  scope TEXT NOT NULL, -- 作用域 (project, customer, global)
  "refId" TEXT, -- 关联ID
  "uploadedBy" TEXT NOT NULL,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  FOREIGN KEY ("uploadedBy") REFERENCES "User"(id)
);

-- Tag table
CREATE TABLE "Tag" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT UNIQUE NOT NULL,
  color TEXT, -- 标签颜色
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- Task table
CREATE TABLE "Task" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  title TEXT NOT NULL,
  description TEXT,
  "projectId" TEXT,
  "assignedTo" TEXT,
  "createdById" TEXT,
  status TEXT DEFAULT 'Pending', -- Pending, InProgress, Completed, Cancelled
  priority TEXT DEFAULT 'Medium', -- Low, Medium, High, Urgent
  "dueDate" TIMESTAMP WITHOUT TIME ZONE,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "completedAt" TIMESTAMP WITHOUT TIME ZONE,
  
  FOREIGN KEY ("projectId") REFERENCES "Project"(id),
  FOREIGN KEY ("assignedTo") REFERENCES "User"(id),
  FOREIGN KEY ("createdById") REFERENCES "User"(id)
);

-- Product and Category Management

-- Product table
CREATE TABLE "Product" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "partNumber" TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL,
  "name_cn" TEXT NOT NULL,
  description TEXT,
  "description_cn" TEXT,
  unit TEXT DEFAULT 'PCS',
  "priceWithTax" REAL,
  "priceWithoutTax" REAL,
  weight REAL,
  volume REAL,
  "hsCode" TEXT,
  "taxRefundRate" REAL, -- 退税率 (%)
  "packagingInfo" TEXT,
  
  -- 将数组字段改为字符串存储，以兼容SQLite
  images TEXT DEFAULT '[]',
  attachments TEXT DEFAULT '[]',
  "isActive" BOOLEAN DEFAULT TRUE,
  notes TEXT,
  "categoryId" TEXT,
  "defaultSupplierId" TEXT, -- 默认供应商ID
  
  FOREIGN KEY ("categoryId") REFERENCES "ProductCategory"(id) ON DELETE SET NULL,
  FOREIGN KEY ("defaultSupplierId") REFERENCES "Supplier"(id) ON DELETE SET NULL,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- ProductCategory table
CREATE TABLE "ProductCategory" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  "name_cn" TEXT,
  description TEXT,
  "parentId" TEXT,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  FOREIGN KEY ("parentId") REFERENCES "ProductCategory"(id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

-- Foreign Trade Basic Data Configuration

-- Port table
CREATE TABLE "Port" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  code TEXT UNIQUE NOT NULL, -- 港口代码，如 CNSHA (上海)
  name TEXT NOT NULL, -- 英文名称
  "name_cn" TEXT NOT NULL, -- 中文名称
  country TEXT NOT NULL, -- 国家代码，如 CN
  "country_cn" TEXT NOT NULL, -- 国家中文名称
  city TEXT, -- 城市
  type TEXT NOT NULL, -- Loading/Destination/Transit
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  description TEXT,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- Incoterm table
CREATE TABLE "Incoterm" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  code TEXT UNIQUE NOT NULL, -- EXW, FOB, CIF等
  name TEXT NOT NULL, -- 英文全称
  "name_cn" TEXT NOT NULL, -- 中文名称
  description TEXT, -- 详细说明
  version TEXT DEFAULT '2020', -- Incoterms版本
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- ShippingMethod table
CREATE TABLE "ShippingMethod" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  code TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL, -- 英文名称
  "name_cn" TEXT NOT NULL, -- 中文名称
  type TEXT NOT NULL, -- Sea/Air/Rail/Road/Express/Multimodal
  description TEXT,
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- PaymentTerm table
CREATE TABLE "PaymentTerm" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  code TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL, -- 英文名称
  "name_cn" TEXT NOT NULL, -- 中文名称
  type TEXT NOT NULL, -- TT/LC/DP/DA/OA/WU/PayPal
  days INTEGER, -- 账期天数（如适用）
  description TEXT,
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- PackingType table
CREATE TABLE "PackingType" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  code TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL, -- 英文名称
  "name_cn" TEXT NOT NULL, -- 中文名称
  description TEXT,
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- ContainerType table
CREATE TABLE "ContainerType" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  code TEXT UNIQUE NOT NULL, -- 20GP, 40GP, 40HQ等
  name TEXT NOT NULL, -- 英文名称
  "name_cn" TEXT NOT NULL, -- 中文名称
  size TEXT, -- 尺寸
  capacity TEXT, -- 容量
  description TEXT,
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- Certification table
CREATE TABLE "Certification" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  code TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL, -- 英文名称
  "name_cn" TEXT NOT NULL, -- 中文名称
  issuer TEXT, -- 发证机构
  description TEXT,
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- TradeType table
CREATE TABLE "TradeType" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  code TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL, -- 英文名称
  "name_cn" TEXT NOT NULL, -- 中文名称
  description TEXT,
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- UnitOfMeasurement table
CREATE TABLE "UnitOfMeasurement" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  code TEXT UNIQUE NOT NULL, -- PCS, KG, TON等
  name TEXT NOT NULL, -- 英文名称
  "name_cn" TEXT NOT NULL, -- 中文名称
  type TEXT NOT NULL, -- Quantity/Weight/Volume/Length
  description TEXT,
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- InsuranceType table
CREATE TABLE "InsuranceType" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  code TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL, -- 英文名称
  "name_cn" TEXT NOT NULL, -- 中文名称
  coverage TEXT, -- 保险范围
  description TEXT,
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- ShippingLine table
CREATE TABLE "ShippingLine" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  code TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL, -- 英文名称
  "name_cn" TEXT NOT NULL, -- 中文名称
  type TEXT NOT NULL, -- Shipping Line/Carrier/Freight Forwarder
  website TEXT,
  contact TEXT,
  description TEXT,
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- CustomsDocument table
CREATE TABLE "CustomsDocument" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  code TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL, -- 英文名称
  "name_cn" TEXT NOT NULL, -- 中文名称
  required BOOLEAN DEFAULT FALSE, -- 是否必需
  description TEXT,
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- Quotation Cost Management

-- QuotationCost table
CREATE TABLE "QuotationCost" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "quotationId" TEXT NOT NULL,
  
  -- 费用类型
  type TEXT NOT NULL, -- domestic_freight, customs_clearance, ocean_freight, insurance等
  name TEXT NOT NULL, -- 英文名称
  "name_cn" TEXT, -- 中文名称
  
  -- 金额（统一以人民币CNY记录）
  amount REAL DEFAULT 0,
  currency TEXT DEFAULT 'CNY',
  
  -- 如果原始是外币，记录外币金额和汇率
  "originalAmount" REAL,
  "originalCurrency" TEXT,
  "exchangeRate" REAL DEFAULT 1.0,
  
  -- 费用来源
  source TEXT DEFAULT 'manual', -- manual（手动录入）, inquiry（询价获得）
  "inquiryId" TEXT, -- 关联询价记录
  
  notes TEXT,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  FOREIGN KEY ("quotationId") REFERENCES "Quotation"(id) ON DELETE CASCADE,
  FOREIGN KEY ("inquiryId") REFERENCES "LogisticsInquiry"(id)
);

-- LogisticsInquiry table
CREATE TABLE "LogisticsInquiry" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "quotationId" TEXT NOT NULL,
  "inquiryNumber" TEXT UNIQUE NOT NULL, -- 询价单号，如 INQ-2025-001
  
  -- 贸易条款和路线信息
  incoterm TEXT NOT NULL, -- FOB, CIF, EXW等
  "portOfLoading" TEXT, -- 起运港
  "portOfDestination" TEXT, -- 目的港
  "shippingMethod" TEXT, -- 运输方式: Sea, Air, Express等
  
  -- 货物信息（从报价单自动生成）
  "totalWeight" REAL, -- 总重量(kg)
  "totalVolume" REAL, -- 总体积(m³)
  "packageCount" INTEGER, -- 件数
  "cargoDescription" TEXT, -- 货物描述
  
  -- 询价服务商列表（JSON格式）
  suppliers JSONB NOT NULL, -- [{ id, name, email, contact }]
  
  -- 询价模板和内容
  template TEXT, -- 生成的询价邮件/文档内容
  
  -- 状态
  status TEXT DEFAULT 'Draft', -- Draft, Sent, Received, Closed
  
  "sentAt" TIMESTAMP WITHOUT TIME ZONE,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  FOREIGN KEY ("quotationId") REFERENCES "Quotation"(id) ON DELETE CASCADE
);

-- LogisticsQuote table
CREATE TABLE "LogisticsQuote" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "inquiryId" TEXT NOT NULL,
  "supplierId" TEXT, -- 关联供应商表（如果已录入系统）
  "supplierName" TEXT NOT NULL, -- 服务商名称
  
  -- 报价明细（JSON格式，支持多个费用项）
  items JSONB NOT NULL, -- [{ type, name, amount, currency, notes }]
  
  -- 总金额
  "totalAmount" REAL NOT NULL,
  currency TEXT DEFAULT 'CNY',
  
  -- 有效期
  "validUntil" TIMESTAMP WITHOUT TIME ZONE,
  
  -- 是否选中
  "isSelected" BOOLEAN DEFAULT FALSE,
  
  -- 附件
  attachments TEXT[] DEFAULT '{}',
  notes TEXT,
  
  "receivedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  FOREIGN KEY ("inquiryId") REFERENCES "LogisticsInquiry"(id) ON DELETE CASCADE
);

-- LogisticsSupplier table
CREATE TABLE "LogisticsSupplier" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL, -- 公司名称
  type TEXT NOT NULL, -- Freight_Forwarder, Customs_Broker, Shipping_Line, Insurance
  
  -- 联系人信息
  contact TEXT, -- 联系人姓名
  email TEXT,
  phone TEXT,
  
  -- 服务范围
  services TEXT[] DEFAULT '{}', -- 提供的服务类型
  routes TEXT[] DEFAULT '{}', -- 擅长的路线
  
  -- 评级
  rating REAL DEFAULT 0,
  
  "isActive" BOOLEAN DEFAULT TRUE,
  notes TEXT,
  
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- Approval System

-- ApprovalFlow table
CREATE TABLE "ApprovalFlow" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL, -- 审批流程名称
  type TEXT NOT NULL, -- quotation, pi, contract, payment_out, payment_in, shipment, production
  description TEXT, -- 描述
  
  -- 审批规则配置（JSON）
  rules JSONB NOT NULL, -- { minAmount, requireMultiLevel, approvers: [...] }
  
  -- 审批层级配置
  levels JSONB NOT NULL, -- [{ level: 1, role: 'Manager', minAmount: 0 }, { level: 2, role: 'Director', minAmount: 10000 }]
  
  "isActive" BOOLEAN DEFAULT TRUE,
  "isDefault" BOOLEAN DEFAULT FALSE, -- 是否为该类型的默认流程
  
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- Approval table
CREATE TABLE "Approval" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "approvalNumber" TEXT UNIQUE NOT NULL, -- 审批单号
  "flowId" TEXT, -- 关联审批流程
  
  -- 审批类型和关联对象
  type TEXT NOT NULL, -- quotation, pi, contract, payment_out, payment_in, shipment, production
  "relatedId" TEXT NOT NULL, -- 关联对象ID
  "relatedType" TEXT NOT NULL, -- Quotation, ProformaInvoice, Contract, Payment等
  "relatedData" JSONB, -- 关联对象的快照数据
  
  -- 审批金额（如适用）
  amount REAL,
  currency TEXT DEFAULT 'CNY',
  
  -- 申请人
  "requesterId" TEXT NOT NULL,
  "requesterName" TEXT NOT NULL,
  "requestReason" TEXT, -- 申请原因
  
  -- 当前审批人
  "currentApproverId" TEXT,
  "currentLevel" INTEGER DEFAULT 1, -- 当前审批层级
  
  -- 审批状态
  status TEXT DEFAULT 'Pending', -- Pending, Approved, Rejected, Cancelled
  priority TEXT DEFAULT 'Normal', -- Low, Normal, High, Urgent
  
  -- 审批意见
  comments TEXT,
  
  -- 时间戳
  "submittedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "approvedAt" TIMESTAMP WITHOUT TIME ZONE,
  "rejectedAt" TIMESTAMP WITHOUT TIME ZONE,
  "cancelledAt" TIMESTAMP WITHOUT TIME ZONE,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  -- 关系
  FOREIGN KEY ("flowId") REFERENCES "ApprovalFlow"(id),
  FOREIGN KEY ("requesterId") REFERENCES "User"(id),
  FOREIGN KEY ("currentApproverId") REFERENCES "User"(id)
);

-- ApprovalHistory table
CREATE TABLE "ApprovalHistory" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "approvalId" TEXT NOT NULL,
  level INTEGER NOT NULL, -- 审批层级
  "approverId" TEXT NOT NULL,
  "approverName" TEXT NOT NULL,
  action TEXT NOT NULL, -- approve, reject, delegate, comment
  comments TEXT,
  
  -- 审批时的数据快照
  snapshot JSONB,
  
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  FOREIGN KEY ("approvalId") REFERENCES "Approval"(id) ON DELETE CASCADE,
  FOREIGN KEY ("approverId") REFERENCES "User"(id)
);

-- Notification System

-- Notification table
CREATE TABLE "Notification" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "userId" TEXT NOT NULL, -- 接收人
  
  type TEXT NOT NULL, -- approval_request, approval_approved, approval_rejected, payment_received, shipment, task_assigned, reminder
  title TEXT NOT NULL, -- 通知标题
  content TEXT NOT NULL, -- 通知内容
  
  -- 关联对象
  "relatedType" TEXT, -- Approval, Payment, Project, Task等
  "relatedId" TEXT, -- 关联对象ID
  "actionUrl" TEXT, -- 操作链接
  
  -- 通知状态
  "isRead" BOOLEAN DEFAULT FALSE,
  "readAt" TIMESTAMP WITHOUT TIME ZONE,
  
  -- 审批关联（如果是审批通知）
  "approvalId" TEXT,
  
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  FOREIGN KEY ("userId") REFERENCES "User"(id),
  FOREIGN KEY ("approvalId") REFERENCES "Approval"(id)
);

-- Indexes for Notification table
CREATE INDEX "idx_notification_user_read" ON "Notification" ("userId", "isRead");
CREATE INDEX "idx_notification_created_at" ON "Notification" ("createdAt");

-- Automated Tasks

-- ScheduledTask table
CREATE TABLE "ScheduledTask" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL, -- 任务名称
  type TEXT NOT NULL, -- reminder, status_update, report_generation
  
  -- 执行规则（Cron表达式）
  "cronExpression" TEXT NOT NULL, -- 如：0 9 * * * (每天9点)
  
  -- 任务配置
  config JSONB NOT NULL, -- 任务具体配置
  
  -- 状态
  "isActive" BOOLEAN DEFAULT TRUE,
  "lastRunAt" TIMESTAMP WITHOUT TIME ZONE,
  "nextRunAt" TIMESTAMP WITHOUT TIME ZONE,
  
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- TaskExecution table
CREATE TABLE "TaskExecution" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "taskId" TEXT NOT NULL,
  
  status TEXT NOT NULL, -- success, failed, running
  result JSONB, -- 执行结果
  error TEXT, -- 错误信息
  
  "startedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "completedAt" TIMESTAMP WITHOUT TIME ZONE,
  
  FOREIGN KEY ("taskId") REFERENCES "ScheduledTask"(id) ON DELETE CASCADE
);

-- Logistics Management

-- ShippingBooking table
CREATE TABLE "ShippingBooking" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "bookingNumber" TEXT UNIQUE NOT NULL, -- 订舱单号
  "projectId" TEXT NOT NULL,
  "piId" TEXT, -- 关联形式发票
  
  -- 承运人信息
  "forwarderId" TEXT, -- 货代ID
  "forwarderName" TEXT, -- 货代名称
  "shippingLineId" TEXT, -- 船公司ID
  "shippingLineName" TEXT, -- 船公司名称
  
  -- 船期信息
  "vesselName" TEXT, -- 船名
  "voyageNumber" TEXT, -- 航次
  
  -- 港口信息
  "portOfLoading" TEXT NOT NULL, -- 起运港
  "portOfDischarge" TEXT NOT NULL, -- 目的港
  "placeOfReceipt" TEXT, -- 收货地
  "placeOfDelivery" TEXT, -- 交货地
  
  -- 时间
  etd TIMESTAMP WITHOUT TIME ZONE, -- 预计离港时间
  eta TIMESTAMP WITHOUT TIME ZONE, -- 预计到港时间
  "actualDeparture" TIMESTAMP WITHOUT TIME ZONE, -- 实际离港时间
  "actualArrival" TIMESTAMP WITHOUT TIME ZONE, -- 实际到港时间
  
  -- 货物信息
  "cargoDescription" TEXT, -- 货物描述
  "totalPackages" INTEGER, -- 总件数
  "totalGrossWeight" REAL, -- 总毛重(kg)
  "totalNetWeight" REAL, -- 总净重(kg)
  "totalVolume" REAL, -- 总体积(m³)
  
  -- 集装箱信息
  containers JSONB, -- [{ containerNo, type, sealNo, packages, weight }]
  
  -- 状态
  status TEXT DEFAULT 'Draft', -- Draft, Confirmed, InTransit, Arrived, Completed, Cancelled
  
  -- 附件和备注
  attachments JSONB,
  notes TEXT,
  
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  -- 关系
  FOREIGN KEY ("projectId") REFERENCES "Project"(id),
  FOREIGN KEY ("piId") REFERENCES "ProformaInvoice"(id)
);

-- BillOfLading table
CREATE TABLE "BillOfLading" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "blNumber" TEXT UNIQUE NOT NULL, -- 提单号
  "bookingId" TEXT NOT NULL,
  "projectId" TEXT NOT NULL,
  
  -- 提单类型
  type TEXT NOT NULL, -- Original (正本), SeaWaybill (海运单), Telex (电放)
  
  -- 托运人、收货人、通知方
  shipper JSONB NOT NULL, -- { name, address, contact }
  consignee JSONB NOT NULL, -- { name, address, contact }
  "notifyParty" JSONB, -- { name, address, contact }
  
  -- 运输路线
  "placeOfReceipt" TEXT, -- 收货地
  "portOfLoading" TEXT NOT NULL, -- 装货港
  "portOfDischarge" TEXT NOT NULL, -- 卸货港
  "placeOfDelivery" TEXT, -- 交货地
  
  -- 船舶信息
  "vesselName" TEXT, -- 船名
  "voyageNumber" TEXT, -- 航次
  
  -- 货物信息
  "cargoDescription" TEXT NOT NULL, -- 货物描述
  "marksAndNumbers" TEXT, -- 唛头
  
  -- 包装信息
  "totalPackages" INTEGER NOT NULL, -- 总件数
  "packageType" TEXT, -- 包装类型
  "totalGrossWeight" REAL NOT NULL, -- 总毛重
  "totalVolume" REAL, -- 总体积
  
  -- 集装箱信息
  containers JSONB, -- [{ containerNo, sealNo, type, packages, weight }]
  
  -- 运费
  "freightPayable" TEXT, -- Prepaid (预付), Collect (到付)
  
  -- 签发信息
  "issueDate" TIMESTAMP WITHOUT TIME ZONE, -- 签发日期
  "issuePlace" TEXT, -- 签发地
  "issuedBy" TEXT, -- 签发人
  
  -- 状态
  status TEXT DEFAULT 'Draft', -- Draft, Issued, Surrendered (已电放), Collected (已提取)
  
  -- 附件（提单扫描件等）
  attachments JSONB,
  notes TEXT,
  
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  -- 关系
  FOREIGN KEY ("bookingId") REFERENCES "ShippingBooking"(id),
  FOREIGN KEY ("projectId") REFERENCES "Project"(id)
);

-- CommercialInvoice table
CREATE TABLE "CommercialInvoice" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "invoiceNumber" TEXT UNIQUE NOT NULL, -- 发票号
  "projectId" TEXT NOT NULL,
  "piId" TEXT, -- 关联形式发票
  "blId" TEXT, -- 关联提单
  
  -- 卖方买方信息
  seller JSONB NOT NULL, -- { name, address, taxId, contact }
  buyer JSONB NOT NULL, -- { name, address, taxId, contact }
  
  -- 发票明细
  items JSONB NOT NULL, -- [{ partNumber, description, quantity, unitPrice, amount, hsCode }]
  
  -- 金额
  "totalAmount" REAL NOT NULL,
  currency TEXT DEFAULT 'USD',
  
  -- 基准货币金额
  "baseTotalAmount" REAL NOT NULL,
  "baseCurrency" TEXT DEFAULT 'CNY',
  "exchangeRate" REAL DEFAULT 7.0,
  
  -- 贸易条款
  "paymentTerms" TEXT,
  "deliveryTerms" TEXT,
  incoterm TEXT,
  
  -- 运输信息
  "portOfLoading" TEXT,
  "portOfDischarge" TEXT,
  "vesselName" TEXT,
  "voyageNumber" TEXT,
  
  -- 签发信息
  "issueDate" TIMESTAMP WITHOUT TIME ZONE NOT NULL,
  "issuePlace" TEXT,
  "issuedBy" TEXT, -- 签发人
  
  -- 状态
  status TEXT DEFAULT 'Draft', -- Draft, Issued, Sent, Customs_Cleared
  
  -- 附件
  attachments JSONB,
  notes TEXT,
  
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  -- 关系
  FOREIGN KEY ("projectId") REFERENCES "Project"(id),
  FOREIGN KEY ("piId") REFERENCES "ProformaInvoice"(id),
  FOREIGN KEY ("blId") REFERENCES "BillOfLading"(id)
);

-- PackingList table
CREATE TABLE "PackingList" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "plNumber" TEXT UNIQUE NOT NULL, -- 装箱单号
  "invoiceId" TEXT NOT NULL, -- 关联商业发票
  "projectId" TEXT NOT NULL,
  
  -- 包装信息
  packages JSONB NOT NULL, -- [{ packageNo, description, quantity, grossWeight, netWeight, volume, dimensions }]
  
  -- 汇总信息
  "totalPackages" INTEGER NOT NULL, -- 总件数
  "totalGrossWeight" REAL NOT NULL, -- 总毛重(kg)
  "totalNetWeight" REAL NOT NULL, -- 总净重(kg)
  "totalVolume" REAL, -- 总体积(m³)
  
  -- 唛头
  "marksAndNumbers" TEXT,
  
  -- 签发信息
  "issueDate" TIMESTAMP WITHOUT TIME ZONE NOT NULL,
  "issuePlace" TEXT,
  "issuedBy" TEXT,
  
  -- 状态
  status TEXT DEFAULT 'Draft', -- Draft, Issued, Sent
  
  -- 附件
  attachments JSONB,
  notes TEXT,
  
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  -- 关系
  FOREIGN KEY ("invoiceId") REFERENCES "CommercialInvoice"(id),
  FOREIGN KEY ("projectId") REFERENCES "Project"(id)
);

-- ShippingTracking table
CREATE TABLE "ShippingTracking" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "bookingId" TEXT, -- 关联订舱
  "blId" TEXT, -- 关联提单
  "projectId" TEXT NOT NULL,
  
  -- 跟踪事件
  "eventType" TEXT NOT NULL, -- departed, in_transit, arrived, customs_clearance, delivered
  "eventDate" TIMESTAMP WITHOUT TIME ZONE NOT NULL, -- 事件时间
  location TEXT, -- 位置
  description TEXT NOT NULL, -- 描述
  
  -- 位置坐标（可选）
  latitude REAL,
  longitude REAL,
  
  -- 状态
  "isImportant" BOOLEAN DEFAULT FALSE, -- 是否为重要节点
  
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  -- 关系
  FOREIGN KEY ("projectId") REFERENCES "Project"(id)
);

-- Financial Reconciliation and Profit Management

-- PaymentReconciliation table
CREATE TABLE "PaymentReconciliation" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "projectId" TEXT NOT NULL,
  
  -- 收款核销
  "paymentInId" TEXT, -- 收款记录ID
  "invoiceId" TEXT, -- 关联发票/PI
  
  -- 付款核销
  "paymentOutId" TEXT, -- 付款记录ID
  "purchaseOrderId" TEXT, -- 关联采购订单
  
  -- 核销金额
  amount REAL NOT NULL,
  currency TEXT DEFAULT 'CNY',
  
  -- 核销状态
  status TEXT DEFAULT 'Reconciled', -- Reconciled, Partial, Pending
  
  -- 差异处理
  difference REAL DEFAULT 0, -- 差异金额
  "differenceReason" TEXT, -- 差异原因
  
  -- 核销人和时间
  "reconciledBy" TEXT NOT NULL,
  "reconciledAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  notes TEXT,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  -- 关系
  FOREIGN KEY ("projectId") REFERENCES "Project"(id),
  FOREIGN KEY ("reconciledBy") REFERENCES "User"(id)
);

-- ProjectProfitDetail table
CREATE TABLE "ProjectProfitDetail" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "projectId" TEXT NOT NULL,
  
  -- 收入
  "totalRevenue" REAL DEFAULT 0, -- 总收入
  revenue JSONB NOT NULL, -- [{ type, amount, currency, source }]
  
  -- 成本
  "totalCost" REAL DEFAULT 0, -- 总成本
  costs JSONB NOT NULL, -- [{ type, amount, currency, description }]
  
  -- 费用明细
  "sampleCost" REAL DEFAULT 0, -- 样品成本
  "purchaseCost" REAL DEFAULT 0, -- 采购成本
  "shippingCost" REAL DEFAULT 0, -- 物流成本
  "customsCost" REAL DEFAULT 0, -- 报关成本
  "otherCost" REAL DEFAULT 0, -- 其他成本
  
  -- 利润
  "grossProfit" REAL DEFAULT 0, -- 毛利润
  "netProfit" REAL DEFAULT 0, -- 净利润
  "profitMargin" REAL DEFAULT 0, -- 利润率(%)
  
  -- 汇兑损益
  "exchangeGainLoss" REAL DEFAULT 0, -- 汇兑损益
  
  -- 核算基准
  "baseCurrency" TEXT DEFAULT 'CNY', -- 核算货币
  "calculatedAt" TIMESTAMP WITHOUT TIME ZONE NOT NULL, -- 核算时间
  "calculatedBy" TEXT NOT NULL, -- 核算人
  
  -- 状态
  status TEXT DEFAULT 'Draft', -- Draft, Confirmed, Finalized
  
  notes TEXT,
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  -- 关系
  FOREIGN KEY ("projectId") REFERENCES "Project"(id),
  FOREIGN KEY ("calculatedBy") REFERENCES "User"(id)
);

-- Exception Handling

-- Exception table
CREATE TABLE "Exception" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "exceptionNumber" TEXT UNIQUE NOT NULL, -- 异常单号
  "projectId" TEXT NOT NULL,
  
  -- 异常类型
  type TEXT NOT NULL, -- qc_failed, sample_rejected, payment_overdue, production_delay, shipment_delay
  severity TEXT DEFAULT 'Medium', -- Low, Medium, High, Critical
  
  -- 异常来源
  "sourceType" TEXT NOT NULL, -- Sample, PurchaseOrder, Payment, Project等
  "sourceId" TEXT NOT NULL, -- 关联对象ID
  
  -- 异常描述
  title TEXT NOT NULL, -- 异常标题
  description TEXT NOT NULL, -- 详细描述
  
  -- 责任方
  "responsibleParty" TEXT, -- Customer, Supplier, Internal, Forwarder
  
  -- 处理信息
  status TEXT DEFAULT 'Open', -- Open, InProgress, Resolved, Closed, Escalated
  "assignedTo" TEXT, -- 处理人
  
  -- 解决方案
  solution TEXT, -- 解决方案
  "actionTaken" TEXT, -- 已采取的行动
  
  -- 影响
  impact JSONB, -- { cost, time, quality }
  
  -- 时间
  "occurredAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "resolvedAt" TIMESTAMP WITHOUT TIME ZONE,
  "closedAt" TIMESTAMP WITHOUT TIME ZONE,
  
  -- 优先级和截止时间
  priority TEXT DEFAULT 'Normal', -- Low, Normal, High, Urgent
  "dueDate" TIMESTAMP WITHOUT TIME ZONE,
  
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  -- 关系
  FOREIGN KEY ("projectId") REFERENCES "Project"(id),
  FOREIGN KEY ("assignedTo") REFERENCES "User"(id)
);

-- ExceptionHistory table
CREATE TABLE "ExceptionHistory" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "exceptionId" TEXT NOT NULL,
  
  action TEXT NOT NULL, -- status_change, assigned, comment, resolved
  "from" TEXT, -- 原状态/值
  "to" TEXT, -- 新状态/值
  "performedBy" TEXT NOT NULL,
  comments TEXT,
  
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  FOREIGN KEY ("exceptionId") REFERENCES "Exception"(id) ON DELETE CASCADE,
  FOREIGN KEY ("performedBy") REFERENCES "User"(id)
);

-- ExceptionReminder table
CREATE TABLE "ExceptionReminder" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "exceptionId" TEXT NOT NULL,
  
  "remindAt" TIMESTAMP WITHOUT TIME ZONE NOT NULL, -- 提醒时间
  "remindType" TEXT NOT NULL, -- before_due, overdue, escalate
  message TEXT NOT NULL,
  
  "isSent" BOOLEAN DEFAULT FALSE,
  "sentAt" TIMESTAMP WITHOUT TIME ZONE,
  
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  FOREIGN KEY ("exceptionId") REFERENCES "Exception"(id) ON DELETE CASCADE
);

-- RFQ Email Tracking Management

-- RFQRecord table
CREATE TABLE "RFQRecord" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "projectId" TEXT NOT NULL,
  "rfqNumber" TEXT UNIQUE NOT NULL, -- RFQ编号，如 RFQ-2025-001
  
  -- 发送信息
  "sentBy" TEXT NOT NULL, -- 发送人ID
  "sentAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(), -- 发送时间
  
  -- 产品信息（快照）
  items JSONB NOT NULL, -- 询价产品列表快照
  documents JSONB, -- 附件文档列表快照
  
  -- 交易条款
  currency TEXT DEFAULT 'USD',
  incoterm TEXT,
  "portOfLoading" TEXT,
  "portOfDestination" TEXT,
  
  -- 状态
  status TEXT DEFAULT 'Sent', -- Sent, PartialReply, AllReplied, Expired
  
  -- 备注
  notes TEXT,
  
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  -- 关系
  FOREIGN KEY ("projectId") REFERENCES "Project"(id) ON DELETE CASCADE,
  FOREIGN KEY ("sentBy") REFERENCES "User"(id)
);

-- RFQSupplierRecord table
CREATE TABLE "RFQSupplierRecord" (
  id TEXT PRIMARY KEY DEFAULT uuid_generate_v4(),
  "rfqId" TEXT NOT NULL,
  "supplierId" TEXT NOT NULL,
  
  -- 发送状态
  "sendStatus" TEXT DEFAULT 'Pending', -- Pending, Sent, Failed
  "sendError" TEXT, -- 发送失败原因
  "sentAt" TIMESTAMP WITHOUT TIME ZONE, -- 实际发送时间
  
  -- 回复状态
  "replyStatus" TEXT DEFAULT 'NoReply', -- NoReply, Replied, Declined
  "repliedAt" TIMESTAMP WITHOUT TIME ZONE, -- 回复时间
  
  -- 回复内容
  "replyContent" TEXT, -- 回复邮件内容
  "replyAttachments" JSONB, -- 回复附件列表 [{ name, path, size }]
  
  -- 报价信息（快照）
  quotation JSONB, -- 供应商报价详情
  
  -- 备注
  notes TEXT,
  
  "createdAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
  
  -- 关系
  FOREIGN KEY ("rfqId") REFERENCES "RFQRecord"(id) ON DELETE CASCADE,
  FOREIGN KEY ("supplierId") REFERENCES "Supplier"(id),
  
  UNIQUE("rfqId", "supplierId")
);

-- Indexes for RFQSupplierRecord table
CREATE INDEX "idx_rfq_supplier_rfq_id" ON "RFQSupplierRecord" ("rfqId");
CREATE INDEX "idx_rfq_supplier_supplier_id" ON "RFQSupplierRecord" ("supplierId");

-- User table
CREATE TABLE IF NOT EXISTS "User" (
  "id" TEXT PRIMARY KEY DEFAULT 'user_' || uuid_generate_v4(),
  "email" TEXT UNIQUE NOT NULL,
  "password" TEXT NOT NULL,
  "firstName" TEXT NOT NULL,
  "lastName" TEXT NOT NULL,
  "company" TEXT,
  "role" TEXT DEFAULT 'User',
  "avatar" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "isActive" BOOLEAN DEFAULT TRUE
);

-- 角色表
CREATE TABLE IF NOT EXISTS "Role" (
  "id" TEXT PRIMARY KEY DEFAULT 'role_' || uuid_generate_v4(),
  "name" TEXT UNIQUE NOT NULL,
  "description" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 权限表
CREATE TABLE IF NOT EXISTS "Permission" (
  "id" TEXT PRIMARY KEY DEFAULT 'perm_' || uuid_generate_v4(),
  "name" TEXT UNIQUE NOT NULL,
  "description" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 角色权限关联表
CREATE TABLE IF NOT EXISTS "RolePermission" (
  "id" TEXT PRIMARY KEY DEFAULT 'rp_' || uuid_generate_v4(),
  "roleId" TEXT NOT NULL,
  "permissionId" TEXT NOT NULL,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("roleId") REFERENCES "Role"("id") ON DELETE CASCADE,
  FOREIGN KEY ("permissionId") REFERENCES "Permission"("id") ON DELETE CASCADE,
  UNIQUE ("roleId", "permissionId")
);

-- 会话表
CREATE TABLE IF NOT EXISTS "Session" (
  "id" TEXT PRIMARY KEY DEFAULT 'sess_' || uuid_generate_v4(),
  "userId" TEXT NOT NULL,
  "token" TEXT UNIQUE NOT NULL,
  "expiresAt" TIMESTAMP WITH TIME ZONE NOT NULL,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE
);

-- 审计日志表
CREATE TABLE IF NOT EXISTS "AuditLog" (
  "id" TEXT PRIMARY KEY DEFAULT 'audit_' || uuid_generate_v4(),
  "userId" TEXT,
  "operation" TEXT NOT NULL,
  "entityType" TEXT NOT NULL,
  "entityId" TEXT,
  "before" JSONB,
  "after" JSONB,
  "timestamp" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "ipAddress" TEXT,
  "userAgent" TEXT,
  FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE SET NULL
);

-- 客户与联系人相关表

-- 客户表
CREATE TABLE IF NOT EXISTS "Customer" (
  "id" TEXT PRIMARY KEY DEFAULT 'cust_' || uuid_generate_v4(),
  "name" TEXT NOT NULL,
  "companyFullName" TEXT,
  "email" TEXT,
  "phone" TEXT,
  "country" TEXT,
  "address" TEXT,
  "creditLevel" TEXT,
  "taxId" TEXT,
  "currency" TEXT DEFAULT 'USD',
  "language" TEXT DEFAULT 'en',
  "ndaUrl" TEXT,
  "companyLogo" TEXT,
  "segment" TEXT,
  "grade" TEXT,
  "ownerId" TEXT,
  "status" TEXT DEFAULT 'Active',
  "notes" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("ownerId") REFERENCES "User"("id") ON DELETE SET NULL
);

-- 客户标签数组表
CREATE TABLE IF NOT EXISTS "Customer_tags" (
  "id" SERIAL PRIMARY KEY,
  "customer_id" TEXT NOT NULL,
  "tag_value" TEXT NOT NULL,
  FOREIGN KEY ("customer_id") REFERENCES "Customer"("id") ON DELETE CASCADE
);

-- 联系人表
CREATE TABLE IF NOT EXISTS "Contact" (
  "id" TEXT PRIMARY KEY DEFAULT 'contact_' || uuid_generate_v4(),
  "customerId" TEXT NOT NULL,
  "name" TEXT NOT NULL,
  "title" TEXT,
  "email" TEXT,
  "phone" TEXT,
  "wechat" TEXT,
  "isPrimary" BOOLEAN DEFAULT FALSE,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("customerId") REFERENCES "Customer"("id") ON DELETE CASCADE
);

-- 线索表
CREATE TABLE IF NOT EXISTS "Lead" (
  "id" TEXT PRIMARY KEY DEFAULT 'lead_' || uuid_generate_v4(),
  "name" TEXT NOT NULL,
  "company" TEXT NOT NULL,
  "title" TEXT,
  "email" TEXT,
  "phone" TEXT,
  "source" TEXT,
  "status" TEXT DEFAULT 'New',
  "priority" TEXT DEFAULT 'Medium',
  "estimatedValue" DECIMAL(15,2),
  "ownerId" TEXT NOT NULL,
  "notes" TEXT,
  "lastContactedAt" TIMESTAMP WITH TIME ZONE,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("ownerId") REFERENCES "User"("id") ON DELETE CASCADE
);

-- 通信日志表
CREATE TABLE IF NOT EXISTS "CommunicationLog" (
  "id" TEXT PRIMARY KEY DEFAULT 'comm_' || uuid_generate_v4(),
  "customerId" TEXT NOT NULL,
  "channel" TEXT NOT NULL,
  "content" TEXT NOT NULL,
  "timestamp" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "createdBy" TEXT,
  FOREIGN KEY ("customerId") REFERENCES "Customer"("id") ON DELETE CASCADE,
  FOREIGN KEY ("createdBy") REFERENCES "User"("id") ON DELETE SET NULL
);

-- 项目与工作流相关表

-- 项目表
CREATE TABLE IF NOT EXISTS "Project" (
  "id" TEXT PRIMARY KEY DEFAULT 'proj_' || uuid_generate_v4(),
  "projectNumber" TEXT UNIQUE NOT NULL,
  "name" TEXT NOT NULL,
  "description" TEXT,
  "customerId" TEXT NOT NULL,
  "ownerId" TEXT NOT NULL,
  "leadId" TEXT,
  "projectType" TEXT DEFAULT 'Customized',
  "stageFlow" TEXT,
  "targetMargin" DECIMAL(5,2),
  "budget" DECIMAL(15,2),
  "budgetCurrency" TEXT DEFAULT 'CNY',
  "estimatedValue" DECIMAL(15,2),
  "currency" TEXT DEFAULT 'USD',
  "startDate" TIMESTAMP WITH TIME ZONE,
  "endDate" TIMESTAMP WITH TIME ZONE,
  "status" TEXT DEFAULT 'Active',
  "stage" TEXT DEFAULT 'Prospecting',
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("customerId") REFERENCES "Customer"("id") ON DELETE CASCADE,
  FOREIGN KEY ("ownerId") REFERENCES "User"("id") ON DELETE CASCADE,
  FOREIGN KEY ("leadId") REFERENCES "Lead"("id") ON DELETE SET NULL
);

-- 工作流定义表
CREATE TABLE IF NOT EXISTS "WorkflowDefinition" (
  "id" TEXT PRIMARY KEY DEFAULT 'wfdef_' || uuid_generate_v4(),
  "name" TEXT NOT NULL,
  "version" TEXT DEFAULT '1.0',
  "description" TEXT,
  "jsonSchema" JSONB NOT NULL,
  "nodes" JSONB[],
  "edges" JSONB[],
  "isActive" BOOLEAN DEFAULT TRUE,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 工作流实例表
CREATE TABLE IF NOT EXISTS "WorkflowInstance" (
  "id" TEXT PRIMARY KEY DEFAULT 'wfinst_' || uuid_generate_v4(),
  "definitionId" TEXT NOT NULL,
  "projectId" TEXT NOT NULL,
  "status" TEXT DEFAULT 'Active',
  "currentContext" JSONB,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "completedAt" TIMESTAMP WITH TIME ZONE,
  FOREIGN KEY ("definitionId") REFERENCES "WorkflowDefinition"("id") ON DELETE CASCADE,
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE
);

-- 工作流节点实例表
CREATE TABLE IF NOT EXISTS "WorkflowNodeInstance" (
  "id" TEXT PRIMARY KEY DEFAULT 'wfnod_' || uuid_generate_v4(),
  "instanceId" TEXT NOT NULL,
  "nodeId" TEXT NOT NULL,
  "status" TEXT DEFAULT 'Pending',
  "assignedTo" TEXT,
  "completedAt" TIMESTAMP WITH TIME ZONE,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("instanceId") REFERENCES "WorkflowInstance"("id") ON DELETE CASCADE,
  FOREIGN KEY ("assignedTo") REFERENCES "User"("id") ON DELETE SET NULL
);

-- 工作流操作表
CREATE TABLE IF NOT EXISTS "WorkflowAction" (
  "id" TEXT PRIMARY KEY DEFAULT 'wfact_' || uuid_generate_v4(),
  "instanceId" TEXT NOT NULL,
  "nodeId" TEXT NOT NULL,
  "action" TEXT NOT NULL,
  "performedBy" TEXT NOT NULL,
  "payload" JSONB,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("instanceId") REFERENCES "WorkflowInstance"("id") ON DELETE CASCADE,
  FOREIGN KEY ("performedBy") REFERENCES "User"("id") ON DELETE CASCADE
);

-- 项目文档表
CREATE TABLE IF NOT EXISTS "ProjectDocument" (
  "id" TEXT PRIMARY KEY DEFAULT 'doc_' || uuid_generate_v4(),
  "projectId" TEXT NOT NULL,
  "name" TEXT NOT NULL,
  "path" TEXT NOT NULL,
  "size" INTEGER NOT NULL,
  "type" TEXT NOT NULL,
  "category" TEXT DEFAULT 'Other',
  "version" TEXT DEFAULT '1.0',
  "parentId" TEXT,
  "isLatest" BOOLEAN DEFAULT TRUE,
  "description" TEXT,
  "visibility" TEXT DEFAULT 'Project',
  "status" TEXT DEFAULT 'Active',
  "uploadedBy" TEXT NOT NULL,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "archivedAt" TIMESTAMP WITH TIME ZONE,
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE,
  FOREIGN KEY ("uploadedBy") REFERENCES "User"("id") ON DELETE CASCADE,
  FOREIGN KEY ("parentId") REFERENCES "ProjectDocument"("id") ON DELETE SET NULL
);

-- 项目文档标签数组表
CREATE TABLE IF NOT EXISTS "ProjectDocument_tags" (
  "id" SERIAL PRIMARY KEY,
  "projectdocument_id" TEXT NOT NULL,
  "tag_value" TEXT NOT NULL,
  FOREIGN KEY ("projectdocument_id") REFERENCES "ProjectDocument"("id") ON DELETE CASCADE
);

-- 里程碑表
CREATE TABLE IF NOT EXISTS "Milestone" (
  "id" TEXT PRIMARY KEY DEFAULT 'mile_' || uuid_generate_v4(),
  "projectId" TEXT NOT NULL,
  "name" TEXT NOT NULL,
  "description" TEXT,
  "plannedAt" TIMESTAMP WITH TIME ZONE NOT NULL,
  "actualAt" TIMESTAMP WITH TIME ZONE,
  "status" TEXT DEFAULT 'Pending',
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE
);

-- 销售相关表

-- 报价表
CREATE TABLE IF NOT EXISTS "Quotation" (
  "id" TEXT PRIMARY KEY DEFAULT 'quo_' || uuid_generate_v4(),
  "quotationNumber" TEXT UNIQUE NOT NULL,
  "projectId" TEXT NOT NULL,
  "customerId" TEXT NOT NULL,
  "currency" TEXT DEFAULT 'USD',
  "baseCurrency" TEXT DEFAULT 'CNY',
  "exchangeRate" DECIMAL(10,6) DEFAULT 7.0,
  "exchangeDate" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "incoterm" TEXT,
  "portOfLoading" TEXT,
  "portOfDestination" TEXT,
  "shippingMethod" TEXT,
  "validUntil" TIMESTAMP WITH TIME ZONE NOT NULL,
  "status" TEXT DEFAULT 'Draft',
  "version" TEXT DEFAULT '1.0',
  "notes" TEXT,
  "terms" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "acceptedAt" TIMESTAMP WITH TIME ZONE,
  "sentAt" TIMESTAMP WITH TIME ZONE,
  "rejectedAt" TIMESTAMP WITH TIME ZONE,
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE,
  FOREIGN KEY ("customerId") REFERENCES "Customer"("id") ON DELETE CASCADE
);

-- 报价项目表
CREATE TABLE IF NOT EXISTS "QuotationItem" (
  "id" TEXT PRIMARY KEY DEFAULT 'qitem_' || uuid_generate_v4(),
  "quotationId" TEXT NOT NULL,
  "partNumber" TEXT NOT NULL,
  "description" TEXT NOT NULL,
  "quantity" DECIMAL(15,2) NOT NULL,
  "unitPrice" DECIMAL(15,2) NOT NULL,
  "baseUnitPrice" DECIMAL(15,2) NOT NULL,
  "taxRate" DECIMAL(5,2) DEFAULT 0.0,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("quotationId") REFERENCES "Quotation"("id") ON DELETE CASCADE
);

-- 合同表
CREATE TABLE IF NOT EXISTS "Contract" (
  "id" TEXT PRIMARY KEY DEFAULT 'cont_' || uuid_generate_v4(),
  "contractNumber" TEXT UNIQUE NOT NULL,
  "projectId" TEXT NOT NULL,
  "quotationId" TEXT,
  "piId" TEXT,
  "customerId" TEXT,
  "title" TEXT NOT NULL,
  "description" TEXT,
  "parties" JSONB NOT NULL,
  "terms" TEXT NOT NULL,
  "totalValue" DECIMAL(15,2),
  "currency" TEXT DEFAULT 'USD',
  "baseTotalValue" DECIMAL(15,2),
  "baseCurrency" TEXT DEFAULT 'CNY',
  "exchangeRate" DECIMAL(10,6) DEFAULT 7.0,
  "exchangeDate" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "effectiveAt" TIMESTAMP WITH TIME ZONE NOT NULL,
  "expiresAt" TIMESTAMP WITH TIME ZONE,
  "status" TEXT DEFAULT 'Draft',
  "signedAt" TIMESTAMP WITH TIME ZONE,
  "signedBy" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE,
  FOREIGN KEY ("quotationId") REFERENCES "Quotation"("id") ON DELETE SET NULL,
  FOREIGN KEY ("customerId") REFERENCES "Customer"("id") ON DELETE SET NULL
);

-- 客户PO表
CREATE TABLE IF NOT EXISTS "CustomerPO" (
  "id" TEXT PRIMARY KEY DEFAULT 'cupo_' || uuid_generate_v4(),
  "poNumber" TEXT UNIQUE NOT NULL,
  "projectId" TEXT,
  "customerId" TEXT NOT NULL,
  "quotationId" TEXT,
  "items" JSONB NOT NULL,
  "totalAmount" DECIMAL(15,2) NOT NULL,
  "currency" TEXT DEFAULT 'USD',
  "baseTotalAmount" DECIMAL(15,2) NOT NULL,
  "baseCurrency" TEXT DEFAULT 'CNY',
  "exchangeRate" DECIMAL(10,6) DEFAULT 7.0,
  "exchangeDate" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "paymentTerms" TEXT,
  "deliveryTerms" TEXT,
  "incoterm" TEXT,
  "deliveryDate" TIMESTAMP WITH TIME ZONE,
  "status" TEXT DEFAULT 'Received',
  "attachments" JSONB,
  "notes" TEXT,
  "receivedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "confirmedAt" TIMESTAMP WITH TIME ZONE,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE SET NULL,
  FOREIGN KEY ("customerId") REFERENCES "Customer"("id") ON DELETE CASCADE,
  FOREIGN KEY ("quotationId") REFERENCES "Quotation"("id") ON DELETE SET NULL
);

-- 形式发票表
CREATE TABLE IF NOT EXISTS "ProformaInvoice" (
  "id" TEXT PRIMARY KEY DEFAULT 'pi_' || uuid_generate_v4(),
  "piNumber" TEXT UNIQUE NOT NULL,
  "projectId" TEXT,
  "customerId" TEXT NOT NULL,
  "quotationId" TEXT,
  "customerPOId" TEXT,
  "items" JSONB NOT NULL,
  "totalAmount" DECIMAL(15,2) NOT NULL,
  "currency" TEXT DEFAULT 'USD',
  "baseTotalAmount" DECIMAL(15,2) NOT NULL,
  "baseCurrency" TEXT DEFAULT 'CNY',
  "exchangeRate" DECIMAL(10,6) DEFAULT 7.0,
  "exchangeDate" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "paymentTerms" TEXT,
  "deliveryTerms" TEXT,
  "incoterm" TEXT,
  "portOfLoading" TEXT,
  "portOfDestination" TEXT,
  "deliveryDate" TIMESTAMP WITH TIME ZONE,
  "bankInfo" JSONB,
  "status" TEXT DEFAULT 'Draft',
  "validUntil" TIMESTAMP WITH TIME ZONE NOT NULL,
  "sentAt" TIMESTAMP WITH TIME ZONE,
  "confirmedAt" TIMESTAMP WITH TIME ZONE,
  "attachments" JSONB,
  "notes" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE SET NULL,
  FOREIGN KEY ("customerId") REFERENCES "Customer"("id") ON DELETE CASCADE,
  FOREIGN KEY ("quotationId") REFERENCES "Quotation"("id") ON DELETE SET NULL
);

-- 销售订单表
CREATE TABLE IF NOT EXISTS "SalesOrder" (
  "id" TEXT PRIMARY KEY DEFAULT 'so_' || uuid_generate_v4(),
  "orderNumber" TEXT UNIQUE NOT NULL,
  "projectId" TEXT NOT NULL,
  "contractId" TEXT NOT NULL,
  "customerId" TEXT,
  "items" JSONB NOT NULL,
  "currency" TEXT DEFAULT 'USD',
  "baseCurrency" TEXT DEFAULT 'CNY',
  "exchangeRate" DECIMAL(10,6) DEFAULT 7.0,
  "exchangeDate" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "deliveryDate" TIMESTAMP WITH TIME ZONE,
  "incoterms" TEXT,
  "status" TEXT DEFAULT 'Pending',
  "notes" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "deliveredAt" TIMESTAMP WITH TIME ZONE,
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE,
  FOREIGN KEY ("contractId") REFERENCES "Contract"("id") ON DELETE CASCADE,
  FOREIGN KEY ("customerId") REFERENCES "Customer"("id") ON DELETE SET NULL
);

-- 采购与供应商相关表

-- 供应商表
CREATE TABLE IF NOT EXISTS "Supplier" (
  "id" TEXT PRIMARY KEY DEFAULT 'supp_' || uuid_generate_v4(),
  "name" TEXT NOT NULL,
  "country" TEXT,
  "address" TEXT,
  "category" TEXT,
  "status" TEXT DEFAULT 'Active',
  "rating" DECIMAL(3,2) DEFAULT 0.0,
  "notes" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 供应商联系人表
CREATE TABLE IF NOT EXISTS "SupplierContact" (
  "id" TEXT PRIMARY KEY DEFAULT 'scont_' || uuid_generate_v4(),
  "supplierId" TEXT NOT NULL,
  "name" TEXT NOT NULL,
  "title" TEXT,
  "email" TEXT,
  "phone" TEXT,
  "isPrimary" BOOLEAN DEFAULT FALSE,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("supplierId") REFERENCES "Supplier"("id") ON DELETE CASCADE
);

-- 供应商评级表
CREATE TABLE IF NOT EXISTS "SupplierRating" (
  "id" TEXT PRIMARY KEY DEFAULT 'srate_' || uuid_generate_v4(),
  "supplierId" TEXT NOT NULL,
  "userId" TEXT NOT NULL,
  "score" DECIMAL(2,1) NOT NULL CHECK ("score" >= 1 AND "score" <= 5),
  "note" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("supplierId") REFERENCES "Supplier"("id") ON DELETE CASCADE,
  FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE
);

-- 请购单表
CREATE TABLE IF NOT EXISTS "PurchaseRequest" (
  "id" TEXT PRIMARY KEY DEFAULT 'preq_' || uuid_generate_v4(),
  "requestId" TEXT UNIQUE NOT NULL,
  "projectId" TEXT NOT NULL,
  "requestedBy" TEXT NOT NULL,
  "items" JSONB NOT NULL,
  "reason" TEXT NOT NULL,
  "budget" DECIMAL(15,2),
  "status" TEXT DEFAULT 'Pending',
  "approvedBy" TEXT,
  "approvedAt" TIMESTAMP WITH TIME ZONE,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE,
  FOREIGN KEY ("requestedBy") REFERENCES "User"("id") ON DELETE CASCADE,
  FOREIGN KEY ("approvedBy") REFERENCES "User"("id") ON DELETE SET NULL
);

-- 采购订单表
CREATE TABLE IF NOT EXISTS "PurchaseOrder" (
  "id" TEXT PRIMARY KEY DEFAULT 'po_' || uuid_generate_v4(),
  "poNumber" TEXT UNIQUE NOT NULL,
  "projectId" TEXT NOT NULL,
  "supplierId" TEXT NOT NULL,
  "salesOrderId" TEXT,
  "purchaseRequestId" TEXT,
  "items" JSONB NOT NULL,
  "currency" TEXT DEFAULT 'CNY',
  "baseCurrency" TEXT DEFAULT 'CNY',
  "exchangeRate" DECIMAL(10,6) DEFAULT 1.0,
  "exchangeDate" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "deliveryDate" TIMESTAMP WITH TIME ZONE,
  "terms" TEXT,
  "status" TEXT DEFAULT 'Pending',
  "notes" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "receivedAt" TIMESTAMP WITH TIME ZONE,
  "receivedBy" TEXT,
  "storageLocation" TEXT,
  "receivingPhotos" JSONB,
  "receivingNotes" TEXT,
  "qcStatus" TEXT,
  "qcCheckedAt" TIMESTAMP WITH TIME ZONE,
  "qcCheckedBy" TEXT,
  "qcPassed" BOOLEAN,
  "qcIssues" TEXT,
  "qcPhotos" JSONB,
  "qcAction" TEXT,
  "qcChecklist" JSONB,
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE,
  FOREIGN KEY ("supplierId") REFERENCES "Supplier"("id") ON DELETE CASCADE,
  FOREIGN KEY ("salesOrderId") REFERENCES "SalesOrder"("id") ON DELETE SET NULL,
  FOREIGN KEY ("purchaseRequestId") REFERENCES "PurchaseRequest"("id") ON DELETE SET NULL
);

-- 检验表
CREATE TABLE IF NOT EXISTS "Inspection" (
  "id" TEXT PRIMARY KEY DEFAULT 'insp_' || uuid_generate_v4(),
  "poId" TEXT NOT NULL,
  "planDate" TIMESTAMP WITH TIME ZONE NOT NULL,
  "criteria" TEXT NOT NULL,
  "inspectorId" TEXT NOT NULL,
  "status" TEXT DEFAULT 'Scheduled',
  "passed" BOOLEAN,
  "defects" JSONB,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "completedAt" TIMESTAMP WITH TIME ZONE,
  FOREIGN KEY ("poId") REFERENCES "PurchaseOrder"("id") ON DELETE CASCADE,
  FOREIGN KEY ("inspectorId") REFERENCES "User"("id") ON DELETE CASCADE
);

-- 检验附件数组表
CREATE TABLE IF NOT EXISTS "Inspection_attachments" (
  "id" SERIAL PRIMARY KEY,
  "inspection_id" TEXT NOT NULL,
  "attachment_value" TEXT NOT NULL,
  FOREIGN KEY ("inspection_id") REFERENCES "Inspection"("id") ON DELETE CASCADE
);

-- 样品相关表

-- 样品表
CREATE TABLE IF NOT EXISTS "Sample" (
  "id" TEXT PRIMARY KEY DEFAULT 'samp_' || uuid_generate_v4(),
  "sampleNumber" TEXT UNIQUE NOT NULL,
  "projectId" TEXT NOT NULL,
  "spec" TEXT NOT NULL,
  "quantity" DECIMAL(10,2) NOT NULL,
  "requirement" TEXT,
  "dueDate" TIMESTAMP WITH TIME ZONE,
  "status" TEXT DEFAULT 'Applied',
  "courier" TEXT,
  "trackingNo" TEXT,
  "shipDate" TIMESTAMP WITH TIME ZONE,
  "receivedBy" TEXT,
  "receivedAt" TIMESTAMP WITH TIME ZONE,
  "note" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE
);

-- 样品成本表
CREATE TABLE IF NOT EXISTS "SampleCost" (
  "id" TEXT PRIMARY KEY DEFAULT 'scost_' || uuid_generate_v4(),
  "sampleId" TEXT NOT NULL,
  "type" TEXT NOT NULL,
  "amount" DECIMAL(15,2) NOT NULL,
  "currency" TEXT DEFAULT 'CNY',
  "baseAmount" DECIMAL(15,2) NOT NULL,
  "baseCurrency" TEXT DEFAULT 'CNY',
  "exchangeRate" DECIMAL(10,6) DEFAULT 1.0,
  "note" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("sampleId") REFERENCES "Sample"("id") ON DELETE CASCADE
);

-- 财务相关表

-- 发票表
CREATE TABLE IF NOT EXISTS "Invoice" (
  "id" TEXT PRIMARY KEY DEFAULT 'inv_' || uuid_generate_v4(),
  "invoiceNumber" TEXT UNIQUE NOT NULL,
  "type" TEXT NOT NULL,
  "projectId" TEXT NOT NULL,
  "refId" TEXT,
  "salesOrderId" TEXT,
  "purchaseOrderId" TEXT,
  "amount" DECIMAL(15,2) NOT NULL,
  "currency" TEXT DEFAULT 'USD',
  "baseAmount" DECIMAL(15,2) NOT NULL,
  "baseCurrency" TEXT DEFAULT 'CNY',
  "exchangeRate" DECIMAL(10,6) DEFAULT 7.0,
  "exchangeDate" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "dueDate" TIMESTAMP WITH TIME ZONE NOT NULL,
  "status" TEXT DEFAULT 'Draft',
  "issuedAt" TIMESTAMP WITH TIME ZONE,
  "paidAt" TIMESTAMP WITH TIME ZONE,
  "notes" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE,
  FOREIGN KEY ("salesOrderId") REFERENCES "SalesOrder"("id") ON DELETE SET NULL,
  FOREIGN KEY ("purchaseOrderId") REFERENCES "PurchaseOrder"("id") ON DELETE SET NULL
);

-- 付款表
CREATE TABLE IF NOT EXISTS "Payment" (
  "id" TEXT PRIMARY KEY DEFAULT 'pay_' || uuid_generate_v4(),
  "paymentNumber" TEXT UNIQUE NOT NULL,
  "type" TEXT NOT NULL,
  "projectId" TEXT NOT NULL,
  "invoiceId" TEXT,
  "amount" DECIMAL(15,2) NOT NULL,
  "currency" TEXT DEFAULT 'USD',
  "baseAmount" DECIMAL(15,2) NOT NULL,
  "baseCurrency" TEXT DEFAULT 'CNY',
  "exchangeRate" DECIMAL(10,6) DEFAULT 7.0,
  "exchangeDate" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "exchangeDifference" DECIMAL(15,2) DEFAULT 0.0,
  "method" TEXT NOT NULL,
  "refId" TEXT,
  "notes" TEXT,
  "settledAt" TIMESTAMP WITH TIME ZONE,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE,
  FOREIGN KEY ("invoiceId") REFERENCES "Invoice"("id") ON DELETE SET NULL
);

-- 汇率表
CREATE TABLE IF NOT EXISTS "ExchangeRate" (
  "id" TEXT PRIMARY KEY DEFAULT 'er_' || uuid_generate_v4(),
  "base" TEXT NOT NULL,
  "quote" TEXT NOT NULL,
  "rate" DECIMAL(15,6) NOT NULL,
  "date" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE ("base", "quote", "date")
);

-- 项目成本表
CREATE TABLE IF NOT EXISTS "ProjectCost" (
  "id" TEXT PRIMARY KEY DEFAULT 'pcost_' || uuid_generate_v4(),
  "projectId" TEXT NOT NULL,
  "type" TEXT NOT NULL,
  "amount" DECIMAL(15,2) NOT NULL,
  "currency" TEXT DEFAULT 'CNY',
  "baseAmount" DECIMAL(15,2) NOT NULL,
  "baseCurrency" TEXT DEFAULT 'CNY',
  "exchangeRate" DECIMAL(10,6) DEFAULT 1.0,
  "description" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE
);

-- 项目利润报表
CREATE TABLE IF NOT EXISTS "ProjectProfitReport" (
  "id" TEXT PRIMARY KEY DEFAULT 'preport_' || uuid_generate_v4(),
  "projectId" TEXT NOT NULL,
  "period" TEXT NOT NULL,
  "revenue" DECIMAL(15,2) NOT NULL,
  "cost" DECIMAL(15,2) NOT NULL,
  "grossProfit" DECIMAL(15,2) NOT NULL,
  "margin" DECIMAL(5,2) NOT NULL,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE
);

-- 通用模型表

-- 文件表
CREATE TABLE IF NOT EXISTS "File" (
  "id" TEXT PRIMARY KEY DEFAULT 'file_' || uuid_generate_v4(),
  "name" TEXT NOT NULL,
  "path" TEXT NOT NULL,
  "size" INTEGER NOT NULL,
  "type" TEXT NOT NULL,
  "scope" TEXT NOT NULL,
  "refId" TEXT,
  "uploadedBy" TEXT NOT NULL,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("uploadedBy") REFERENCES "User"("id") ON DELETE CASCADE
);

-- 文件标签数组表
CREATE TABLE IF NOT EXISTS "File_tags" (
  "id" SERIAL PRIMARY KEY,
  "file_id" TEXT NOT NULL,
  "tag_value" TEXT NOT NULL,
  FOREIGN KEY ("file_id") REFERENCES "File"("id") ON DELETE CASCADE
);

-- 标签表
CREATE TABLE IF NOT EXISTS "Tag" (
  "id" TEXT PRIMARY KEY DEFAULT 'tag_' || uuid_generate_v4(),
  "name" TEXT UNIQUE NOT NULL,
  "color" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 任务表
CREATE TABLE IF NOT EXISTS "Task" (
  "id" TEXT PRIMARY KEY DEFAULT 'task_' || uuid_generate_v4(),
  "title" TEXT NOT NULL,
  "description" TEXT,
  "projectId" TEXT,
  "assignedTo" TEXT,
  "createdById" TEXT,
  "status" TEXT DEFAULT 'Pending',
  "priority" TEXT DEFAULT 'Medium',
  "dueDate" TIMESTAMP WITH TIME ZONE,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "completedAt" TIMESTAMP WITH TIME ZONE,
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE SET NULL,
  FOREIGN KEY ("assignedTo") REFERENCES "User"("id") ON DELETE SET NULL,
  FOREIGN KEY ("createdById") REFERENCES "User"("id") ON DELETE SET NULL
);

-- 产品与分类表

-- 产品表
CREATE TABLE IF NOT EXISTS "Product" (
  "id" TEXT PRIMARY KEY DEFAULT 'prod_' || uuid_generate_v4(),
  "partNumber" TEXT UNIQUE NOT NULL,
  "name" TEXT NOT NULL,
  "name_cn" TEXT NOT NULL,
  "description" TEXT,
  "description_cn" TEXT,
  "unit" TEXT DEFAULT 'PCS',
  "priceWithTax" DECIMAL(15,2),
  "priceWithoutTax" DECIMAL(15,2),
  "weight" DECIMAL(10,3),
  "volume" DECIMAL(10,3),
  "hsCode" TEXT,
  "taxRefundRate" DECIMAL(5,2),
  "packagingInfo" TEXT,
  "images" TEXT DEFAULT '[]',
  "attachments" TEXT DEFAULT '[]',
  "isActive" BOOLEAN DEFAULT TRUE,
  "notes" TEXT,
  "categoryId" TEXT,
  "defaultSupplierId" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("categoryId") REFERENCES "ProductCategory"("id") ON DELETE SET NULL,
  FOREIGN KEY ("defaultSupplierId") REFERENCES "Supplier"("id") ON DELETE SET NULL
);

-- 产品分类表
CREATE TABLE IF NOT EXISTS "ProductCategory" (
  "id" TEXT PRIMARY KEY DEFAULT 'pcat_' || uuid_generate_v4(),
  "name" TEXT NOT NULL,
  "name_cn" TEXT,
  "description" TEXT,
  "parentId" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("parentId") REFERENCES "ProductCategory"("id") ON DELETE SET NULL
);

-- 模板表
CREATE TABLE IF NOT EXISTS "Template" (
  "id" TEXT PRIMARY KEY DEFAULT 'tmpl_' || uuid_generate_v4(),
  "name" TEXT NOT NULL,
  "description" TEXT,
  "category" TEXT,
  "status" TEXT DEFAULT 'Active',
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 外贸基础数据配置表

-- 港口表
CREATE TABLE IF NOT EXISTS "Port" (
  "id" TEXT PRIMARY KEY DEFAULT 'port_' || uuid_generate_v4(),
  "code" TEXT UNIQUE NOT NULL,
  "name" TEXT NOT NULL,
  "name_cn" TEXT NOT NULL,
  "country" TEXT NOT NULL,
  "country_cn" TEXT NOT NULL,
  "city" TEXT,
  "type" TEXT NOT NULL,
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "description" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 贸易术语表
CREATE TABLE IF NOT EXISTS "Incoterm" (
  "id" TEXT PRIMARY KEY DEFAULT 'inc_' || uuid_generate_v4(),
  "code" TEXT UNIQUE NOT NULL,
  "name" TEXT NOT NULL,
  "name_cn" TEXT NOT NULL,
  "description" TEXT,
  "version" TEXT DEFAULT '2020',
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 运输方式表
CREATE TABLE IF NOT EXISTS "ShippingMethod" (
  "id" TEXT PRIMARY KEY DEFAULT 'ship_' || uuid_generate_v4(),
  "code" TEXT UNIQUE NOT NULL,
  "name" TEXT NOT NULL,
  "name_cn" TEXT NOT NULL,
  "type" TEXT NOT NULL,
  "description" TEXT,
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 付款方式表
CREATE TABLE IF NOT EXISTS "PaymentTerm" (
  "id" TEXT PRIMARY KEY DEFAULT 'pmt_' || uuid_generate_v4(),
  "code" TEXT UNIQUE NOT NULL,
  "name" TEXT NOT NULL,
  "name_cn" TEXT NOT NULL,
  "type" TEXT NOT NULL,
  "days" INTEGER,
  "description" TEXT,
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 包装类型表
CREATE TABLE IF NOT EXISTS "PackingType" (
  "id" TEXT PRIMARY KEY DEFAULT 'pack_' || uuid_generate_v4(),
  "code" TEXT UNIQUE NOT NULL,
  "name" TEXT NOT NULL,
  "name_cn" TEXT NOT NULL,
  "description" TEXT,
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 集装箱类型表
CREATE TABLE IF NOT EXISTS "ContainerType" (
  "id" TEXT PRIMARY KEY DEFAULT 'conttype_' || uuid_generate_v4(),
  "code" TEXT UNIQUE NOT NULL,
  "name" TEXT NOT NULL,
  "name_cn" TEXT NOT NULL,
  "size" TEXT,
  "capacity" TEXT,
  "description" TEXT,
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 证书认证类型表
CREATE TABLE IF NOT EXISTS "Certification" (
  "id" TEXT PRIMARY KEY DEFAULT 'cert_' || uuid_generate_v4(),
  "code" TEXT UNIQUE NOT NULL,
  "name" TEXT NOT NULL,
  "name_cn" TEXT NOT NULL,
  "issuer" TEXT,
  "description" TEXT,
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 贸易类型表
CREATE TABLE IF NOT EXISTS "TradeType" (
  "id" TEXT PRIMARY KEY DEFAULT 'trade_' || uuid_generate_v4(),
  "code" TEXT UNIQUE NOT NULL,
  "name" TEXT NOT NULL,
  "name_cn" TEXT NOT NULL,
  "description" TEXT,
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 计量单位表
CREATE TABLE IF NOT EXISTS "UnitOfMeasurement" (
  "id" TEXT PRIMARY KEY DEFAULT 'uom_' || uuid_generate_v4(),
  "code" TEXT UNIQUE NOT NULL,
  "name" TEXT NOT NULL,
  "name_cn" TEXT NOT NULL,
  "type" TEXT NOT NULL,
  "description" TEXT,
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 保险类型表
CREATE TABLE IF NOT EXISTS "InsuranceType" (
  "id" TEXT PRIMARY KEY DEFAULT 'ins_' || uuid_generate_v4(),
  "code" TEXT UNIQUE NOT NULL,
  "name" TEXT NOT NULL,
  "name_cn" TEXT NOT NULL,
  "coverage" TEXT,
  "description" TEXT,
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 船公司承运人表
CREATE TABLE IF NOT EXISTS "ShippingLine" (
  "id" TEXT PRIMARY KEY DEFAULT 'sline_' || uuid_generate_v4(),
  "code" TEXT UNIQUE NOT NULL,
  "name" TEXT NOT NULL,
  "name_cn" TEXT NOT NULL,
  "type" TEXT NOT NULL,
  "website" TEXT,
  "contact" TEXT,
  "description" TEXT,
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 报关文件类型表
CREATE TABLE IF NOT EXISTS "CustomsDocument" (
  "id" TEXT PRIMARY KEY DEFAULT 'cudoc_' || uuid_generate_v4(),
  "code" TEXT UNIQUE NOT NULL,
  "name" TEXT NOT NULL,
  "name_cn" TEXT NOT NULL,
  "required" BOOLEAN DEFAULT FALSE,
  "description" TEXT,
  "isActive" BOOLEAN DEFAULT TRUE,
  "sortOrder" INTEGER DEFAULT 0,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 报价费用管理表

-- 报价费用表
CREATE TABLE IF NOT EXISTS "QuotationCost" (
  "id" TEXT PRIMARY KEY DEFAULT 'qcost_' || uuid_generate_v4(),
  "quotationId" TEXT NOT NULL,
  "type" TEXT NOT NULL,
  "name" TEXT NOT NULL,
  "name_cn" TEXT,
  "amount" DECIMAL(15,2) DEFAULT 0,
  "currency" TEXT DEFAULT 'CNY',
  "originalAmount" DECIMAL(15,2),
  "originalCurrency" TEXT,
  "exchangeRate" DECIMAL(10,6) DEFAULT 1.0,
  "source" TEXT DEFAULT 'manual',
  "inquiryId" TEXT,
  "notes" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("quotationId") REFERENCES "Quotation"("id") ON DELETE CASCADE,
  FOREIGN KEY ("inquiryId") REFERENCES "LogisticsInquiry"("id") ON DELETE SET NULL
);

-- 物流询价记录表
CREATE TABLE IF NOT EXISTS "LogisticsInquiry" (
  "id" TEXT PRIMARY KEY DEFAULT 'linq_' || uuid_generate_v4(),
  "quotationId" TEXT NOT NULL,
  "inquiryNumber" TEXT UNIQUE NOT NULL,
  "incoterm" TEXT NOT NULL,
  "portOfLoading" TEXT,
  "portOfDestination" TEXT,
  "shippingMethod" TEXT,
  "totalWeight" DECIMAL(10,3),
  "totalVolume" DECIMAL(10,3),
  "packageCount" INTEGER,
  "cargoDescription" TEXT,
  "suppliers" JSONB NOT NULL,
  "template" TEXT,
  "status" TEXT DEFAULT 'Draft',
  "sentAt" TIMESTAMP WITH TIME ZONE,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("quotationId") REFERENCES "Quotation"("id") ON DELETE CASCADE
);

-- 物流服务商报价表
CREATE TABLE IF NOT EXISTS "LogisticsQuote" (
  "id" TEXT PRIMARY KEY DEFAULT 'lqte_' || uuid_generate_v4(),
  "inquiryId" TEXT NOT NULL,
  "supplierId" TEXT,
  "supplierName" TEXT NOT NULL,
  "items" JSONB NOT NULL,
  "totalAmount" DECIMAL(15,2) NOT NULL,
  "currency" TEXT DEFAULT 'CNY',
  "validUntil" TIMESTAMP WITH TIME ZONE,
  "isSelected" BOOLEAN DEFAULT FALSE,
  "notes" TEXT,
  "receivedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("inquiryId") REFERENCES "LogisticsInquiry"("id") ON DELETE CASCADE
);

-- 物流服务商表
CREATE TABLE IF NOT EXISTS "LogisticsSupplier" (
  "id" TEXT PRIMARY KEY DEFAULT 'lsupp_' || uuid_generate_v4(),
  "name" TEXT NOT NULL,
  "type" TEXT NOT NULL,
  "contact" TEXT,
  "email" TEXT,
  "phone" TEXT,
  "rating" DECIMAL(3,2) DEFAULT 0,
  "isActive" BOOLEAN DEFAULT TRUE,
  "notes" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 物流服务商服务数组表
CREATE TABLE IF NOT EXISTS "LogisticsSupplier_services" (
  "id" SERIAL PRIMARY KEY,
  "logisticssupplier_id" TEXT NOT NULL,
  "service_value" TEXT NOT NULL,
  FOREIGN KEY ("logisticssupplier_id") REFERENCES "LogisticsSupplier"("id") ON DELETE CASCADE
);

-- 物流服务商路线数组表
CREATE TABLE IF NOT EXISTS "LogisticsSupplier_routes" (
  "id" SERIAL PRIMARY KEY,
  "logisticssupplier_id" TEXT NOT NULL,
  "route_value" TEXT NOT NULL,
  FOREIGN KEY ("logisticssupplier_id") REFERENCES "LogisticsSupplier"("id") ON DELETE CASCADE
);

-- 物流服务商附件数组表
CREATE TABLE IF NOT EXISTS "LogisticsQuote_attachments" (
  "id" SERIAL PRIMARY KEY,
  "logisticsquote_id" TEXT NOT NULL,
  "attachment_value" TEXT NOT NULL,
  FOREIGN KEY ("logisticsquote_id") REFERENCES "LogisticsQuote"("id") ON DELETE CASCADE
);

-- 审批系统表

-- 审批流程表
CREATE TABLE IF NOT EXISTS "ApprovalFlow" (
  "id" TEXT PRIMARY KEY DEFAULT 'af_' || uuid_generate_v4(),
  "name" TEXT NOT NULL,
  "type" TEXT NOT NULL,
  "description" TEXT,
  "rules" JSONB NOT NULL,
  "levels" JSONB NOT NULL,
  "isActive" BOOLEAN DEFAULT TRUE,
  "isDefault" BOOLEAN DEFAULT FALSE,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 审批记录表
CREATE TABLE IF NOT EXISTS "Approval" (
  "id" TEXT PRIMARY KEY DEFAULT 'app_' || uuid_generate_v4(),
  "approvalNumber" TEXT UNIQUE NOT NULL,
  "flowId" TEXT,
  "type" TEXT NOT NULL,
  "relatedId" TEXT NOT NULL,
  "relatedType" TEXT NOT NULL,
  "relatedData" JSONB,
  "amount" DECIMAL(15,2),
  "currency" TEXT DEFAULT 'CNY',
  "requesterId" TEXT NOT NULL,
  "requesterName" TEXT NOT NULL,
  "requestReason" TEXT,
  "currentApproverId" TEXT,
  "currentLevel" INTEGER DEFAULT 1,
  "status" TEXT DEFAULT 'Pending',
  "priority" TEXT DEFAULT 'Normal',
  "comments" TEXT,
  "submittedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "approvedAt" TIMESTAMP WITH TIME ZONE,
  "rejectedAt" TIMESTAMP WITH TIME ZONE,
  "cancelledAt" TIMESTAMP WITH TIME ZONE,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("flowId") REFERENCES "ApprovalFlow"("id") ON DELETE SET NULL,
  FOREIGN KEY ("requesterId") REFERENCES "User"("id") ON DELETE CASCADE,
  FOREIGN KEY ("currentApproverId") REFERENCES "User"("id") ON DELETE SET NULL
);

-- 审批历史记录表
CREATE TABLE IF NOT EXISTS "ApprovalHistory" (
  "id" TEXT PRIMARY KEY DEFAULT 'ah_' || uuid_generate_v4(),
  "approvalId" TEXT NOT NULL,
  "level" INTEGER NOT NULL,
  "approverId" TEXT NOT NULL,
  "approverName" TEXT NOT NULL,
  "action" TEXT NOT NULL,
  "comments" TEXT,
  "snapshot" JSONB,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("approvalId") REFERENCES "Approval"("id") ON DELETE CASCADE,
  FOREIGN KEY ("approverId") REFERENCES "User"("id") ON DELETE CASCADE
);

-- 通知系统表

-- 通知表
CREATE TABLE IF NOT EXISTS "Notification" (
  "id" TEXT PRIMARY KEY DEFAULT 'not_' || uuid_generate_v4(),
  "userId" TEXT NOT NULL,
  "type" TEXT NOT NULL,
  "title" TEXT NOT NULL,
  "content" TEXT NOT NULL,
  "relatedType" TEXT,
  "relatedId" TEXT,
  "actionUrl" TEXT,
  "isRead" BOOLEAN DEFAULT FALSE,
  "readAt" TIMESTAMP WITH TIME ZONE,
  "approvalId" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE,
  FOREIGN KEY ("approvalId") REFERENCES "Approval"("id") ON DELETE SET NULL
);

-- 索引优化

-- 在常用查询字段上创建索引
CREATE INDEX IF NOT EXISTS idx_customer_owner_id ON "Customer"("ownerId");
CREATE INDEX IF NOT EXISTS idx_project_customer_id ON "Project"("customerId");
CREATE INDEX IF NOT EXISTS idx_project_owner_id ON "Project"("ownerId");
CREATE INDEX IF NOT EXISTS idx_project_status ON "Project"("status");
CREATE INDEX IF NOT EXISTS idx_quotation_project_id ON "Quotation"("projectId");
CREATE INDEX IF NOT EXISTS idx_quotation_customer_id ON "Quotation"("customerId");
CREATE INDEX IF NOT EXISTS idx_invoice_project_id ON "Invoice"("projectId");
CREATE INDEX IF NOT EXISTS idx_invoice_sales_order_id ON "Invoice"("salesOrderId");
CREATE INDEX IF NOT EXISTS idx_invoice_purchase_order_id ON "Invoice"("purchaseOrderId");
CREATE INDEX IF NOT EXISTS idx_invoice_status ON "Invoice"("status");
CREATE INDEX IF NOT EXISTS idx_payment_project_id ON "Payment"("projectId");
CREATE INDEX IF NOT EXISTS idx_payment_invoice_id ON "Payment"("invoiceId");
CREATE INDEX IF NOT EXISTS idx_task_project_id ON "Task"("projectId");
CREATE INDEX IF NOT EXISTS idx_task_assigned_to ON "Task"("assignedTo");
CREATE INDEX IF NOT EXISTS idx_purchase_order_project_id ON "PurchaseOrder"("projectId");
CREATE INDEX IF NOT EXISTS idx_purchase_order_supplier_id ON "PurchaseOrder"("supplierId");
CREATE INDEX IF NOT EXISTS idx_purchase_order_sales_order_id ON "PurchaseOrder"("salesOrderId");
CREATE INDEX IF NOT EXISTS idx_purchase_order_status ON "PurchaseOrder"("status");
CREATE INDEX IF NOT EXISTS idx_notification_user_id ON "Notification"("userId");
CREATE INDEX IF NOT EXISTS idx_notification_is_read ON "Notification"("isRead");
CREATE INDEX IF NOT EXISTS idx_approval_requester_id ON "Approval"("requesterId");
CREATE INDEX IF NOT EXISTS idx_approval_current_approver_id ON "Approval"("currentApproverId");
CREATE INDEX IF NOT EXISTS idx_approval_status ON "Approval"("status");

-- 外键约束补充
ALTER TABLE "Customer" ADD CONSTRAINT fk_customer_owner FOREIGN KEY ("ownerId") REFERENCES "User"("id") ON DELETE SET NULL;
ALTER TABLE "Contact" ADD CONSTRAINT fk_contact_customer FOREIGN KEY ("customerId") REFERENCES "Customer"("id") ON DELETE CASCADE;
ALTER TABLE "Lead" ADD CONSTRAINT fk_lead_owner FOREIGN KEY ("ownerId") REFERENCES "User"("id") ON DELETE CASCADE;
ALTER TABLE "CommunicationLog" ADD CONSTRAINT fk_commlog_customer FOREIGN KEY ("customerId") REFERENCES "Customer"("id") ON DELETE CASCADE;
ALTER TABLE "CommunicationLog" ADD CONSTRAINT fk_commlog_user FOREIGN KEY ("createdBy") REFERENCES "User"("id") ON DELETE SET NULL;
ALTER TABLE "Project" ADD CONSTRAINT fk_project_customer FOREIGN KEY ("customerId") REFERENCES "Customer"("id") ON DELETE CASCADE;
ALTER TABLE "Project" ADD CONSTRAINT fk_project_owner FOREIGN KEY ("ownerId") REFERENCES "User"("id") ON DELETE CASCADE;
ALTER TABLE "Project" ADD CONSTRAINT fk_project_lead FOREIGN KEY ("leadId") REFERENCES "Lead"("id") ON DELETE SET NULL;
ALTER TABLE "WorkflowInstance" ADD CONSTRAINT fk_workflowinst_def FOREIGN KEY ("definitionId") REFERENCES "WorkflowDefinition"("id") ON DELETE CASCADE;
ALTER TABLE "WorkflowInstance" ADD CONSTRAINT fk_workflowinst_project FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE;
ALTER TABLE "WorkflowNodeInstance" ADD CONSTRAINT fk_workflownodeinst_instance FOREIGN KEY ("instanceId") REFERENCES "WorkflowInstance"("id") ON DELETE CASCADE;
ALTER TABLE "WorkflowNodeInstance" ADD CONSTRAINT fk_workflownodeinst_assignee FOREIGN KEY ("assignedTo") REFERENCES "User"("id") ON DELETE SET NULL;
ALTER TABLE "WorkflowAction" ADD CONSTRAINT fk_workflowaction_instance FOREIGN KEY ("instanceId") REFERENCES "WorkflowInstance"("id") ON DELETE CASCADE;
ALTER TABLE "WorkflowAction" ADD CONSTRAINT fk_workflowaction_performer FOREIGN KEY ("performedBy") REFERENCES "User"("id") ON DELETE CASCADE;
ALTER TABLE "ProjectDocument" ADD CONSTRAINT fk_projectdoc_project FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE;
ALTER TABLE "ProjectDocument" ADD CONSTRAINT fk_projectdoc_uploader FOREIGN KEY ("uploadedBy") REFERENCES "User"("id") ON DELETE CASCADE;
ALTER TABLE "ProjectDocument" ADD CONSTRAINT fk_projectdoc_parent FOREIGN KEY ("parentId") REFERENCES "ProjectDocument"("id") ON DELETE SET NULL;
ALTER TABLE "Milestone" ADD CONSTRAINT fk_milestone_project FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE;
ALTER TABLE "Quotation" ADD CONSTRAINT fk_quotation_project FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE;
ALTER TABLE "Quotation" ADD CONSTRAINT fk_quotation_customer FOREIGN KEY ("customerId") REFERENCES "Customer"("id") ON DELETE CASCADE;
ALTER TABLE "QuotationItem" ADD CONSTRAINT fk_quotationitem_quotation FOREIGN KEY ("quotationId") REFERENCES "Quotation"("id") ON DELETE CASCADE;
ALTER TABLE "Contract" ADD CONSTRAINT fk_contract_project FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE;
ALTER TABLE "Contract" ADD CONSTRAINT fk_contract_quotation FOREIGN KEY ("quotationId") REFERENCES "Quotation"("id") ON DELETE SET NULL;
ALTER TABLE "Contract" ADD CONSTRAINT fk_contract_customer FOREIGN KEY ("customerId") REFERENCES "Customer"("id") ON DELETE SET NULL;
ALTER TABLE "CustomerPO" ADD CONSTRAINT fk_customerpo_project FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE SET NULL;
ALTER TABLE "CustomerPO" ADD CONSTRAINT fk_customerpo_customer FOREIGN KEY ("customerId") REFERENCES "Customer"("id") ON DELETE CASCADE;
ALTER TABLE "CustomerPO" ADD CONSTRAINT fk_customerpo_quotation FOREIGN KEY ("quotationId") REFERENCES "Quotation"("id") ON DELETE SET NULL;
ALTER TABLE "ProformaInvoice" ADD CONSTRAINT fk_pi_project FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE SET NULL;
ALTER TABLE "ProformaInvoice" ADD CONSTRAINT fk_pi_customer FOREIGN KEY ("customerId") REFERENCES "Customer"("id") ON DELETE CASCADE;
ALTER TABLE "ProformaInvoice" ADD CONSTRAINT fk_pi_quotation FOREIGN KEY ("quotationId") REFERENCES "Quotation"("id") ON DELETE SET NULL;
ALTER TABLE "ProformaInvoice" ADD CONSTRAINT fk_pi_customerpo FOREIGN KEY ("customerPOId") REFERENCES "CustomerPO"("id") ON DELETE SET NULL;
ALTER TABLE "SalesOrder" ADD CONSTRAINT fk_salesorder_project FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE;
ALTER TABLE "SalesOrder" ADD CONSTRAINT fk_salesorder_contract FOREIGN KEY ("contractId") REFERENCES "Contract"("id") ON DELETE CASCADE;
ALTER TABLE "SalesOrder" ADD CONSTRAINT fk_salesorder_customer FOREIGN KEY ("customerId") REFERENCES "Customer"("id") ON DELETE SET NULL;
ALTER TABLE "SupplierRating" ADD CONSTRAINT fk_supplierrating_supplier FOREIGN KEY ("supplierId") REFERENCES "Supplier"("id") ON DELETE CASCADE;
ALTER TABLE "SupplierRating" ADD CONSTRAINT fk_supplierrating_user FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE;
ALTER TABLE "PurchaseRequest" ADD CONSTRAINT fk_purchaserequest_project FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE;
ALTER TABLE "PurchaseRequest" ADD CONSTRAINT fk_purchaserequest_requester FOREIGN KEY ("requestedBy") REFERENCES "User"("id") ON DELETE CASCADE;
ALTER TABLE "PurchaseRequest" ADD CONSTRAINT fk_purchaserequest_approver FOREIGN KEY ("approvedBy") REFERENCES "User"("id") ON DELETE SET NULL;
ALTER TABLE "PurchaseOrder" ADD CONSTRAINT fk_purchaseorder_project FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE;
ALTER TABLE "PurchaseOrder" ADD CONSTRAINT fk_purchaseorder_supplier FOREIGN KEY ("supplierId") REFERENCES "Supplier"("id") ON DELETE CASCADE;
ALTER TABLE "PurchaseOrder" ADD CONSTRAINT fk_purchaseorder_salesorder FOREIGN KEY ("salesOrderId") REFERENCES "SalesOrder"("id") ON DELETE SET NULL;
ALTER TABLE "PurchaseOrder" ADD CONSTRAINT fk_purchaseorder_purchaserequest FOREIGN KEY ("purchaseRequestId") REFERENCES "PurchaseRequest"("id") ON DELETE SET NULL;
ALTER TABLE "Inspection" ADD CONSTRAINT fk_inspection_po FOREIGN KEY ("poId") REFERENCES "PurchaseOrder"("id") ON DELETE CASCADE;
ALTER TABLE "Inspection" ADD CONSTRAINT fk_inspection_inspector FOREIGN KEY ("inspectorId") REFERENCES "User"("id") ON DELETE CASCADE;
ALTER TABLE "Sample" ADD CONSTRAINT fk_sample_project FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE;
ALTER TABLE "SampleCost" ADD CONSTRAINT fk_samplecost_sample FOREIGN KEY ("sampleId") REFERENCES "Sample"("id") ON DELETE CASCADE;
ALTER TABLE "Invoice" ADD CONSTRAINT fk_invoice_project FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE;
ALTER TABLE "Invoice" ADD CONSTRAINT fk_invoice_salesorder FOREIGN KEY ("salesOrderId") REFERENCES "SalesOrder"("id") ON DELETE SET NULL;
ALTER TABLE "Invoice" ADD CONSTRAINT fk_invoice_purchaseorder FOREIGN KEY ("purchaseOrderId") REFERENCES "PurchaseOrder"("id") ON DELETE SET NULL;
ALTER TABLE "Payment" ADD CONSTRAINT fk_payment_project FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE;
ALTER TABLE "Payment" ADD CONSTRAINT fk_payment_invoice FOREIGN KEY ("invoiceId") REFERENCES "Invoice"("id") ON DELETE SET NULL;
ALTER TABLE "ProjectCost" ADD CONSTRAINT fk_projectcost_project FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE;
ALTER TABLE "ProjectProfitReport" ADD CONSTRAINT fk_projectprofitreport_project FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE;
ALTER TABLE "File" ADD CONSTRAINT fk_file_uploader FOREIGN KEY ("uploadedBy") REFERENCES "User"("id") ON DELETE CASCADE;
ALTER TABLE "Task" ADD CONSTRAINT fk_task_project FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE SET NULL;
ALTER TABLE "Task" ADD CONSTRAINT fk_task_assignee FOREIGN KEY ("assignedTo") REFERENCES "User"("id") ON DELETE SET NULL;
ALTER TABLE "Task" ADD CONSTRAINT fk_task_creator FOREIGN KEY ("createdById") REFERENCES "User"("id") ON DELETE SET NULL;
ALTER TABLE "Product" ADD CONSTRAINT fk_product_category FOREIGN KEY ("categoryId") REFERENCES "ProductCategory"("id") ON DELETE SET NULL;
ALTER TABLE "Product" ADD CONSTRAINT fk_product_defaultsupplier FOREIGN KEY ("defaultSupplierId") REFERENCES "Supplier"("id") ON DELETE SET NULL;
ALTER TABLE "ProductCategory" ADD CONSTRAINT fk_productcategory_parent FOREIGN KEY ("parentId") REFERENCES "ProductCategory"("id") ON DELETE SET NULL;
ALTER TABLE "QuotationCost" ADD CONSTRAINT fk_quotationcost_quotation FOREIGN KEY ("quotationId") REFERENCES "Quotation"("id") ON DELETE CASCADE;
ALTER TABLE "QuotationCost" ADD CONSTRAINT fk_quotationcost_inquiry FOREIGN KEY ("inquiryId") REFERENCES "LogisticsInquiry"("id") ON DELETE SET NULL;
ALTER TABLE "LogisticsInquiry" ADD CONSTRAINT fk_logisticsinquiry_quotation FOREIGN KEY ("quotationId") REFERENCES "Quotation"("id") ON DELETE CASCADE;
ALTER TABLE "LogisticsQuote" ADD CONSTRAINT fk_logisticsquote_inquiry FOREIGN KEY ("inquiryId") REFERENCES "LogisticsInquiry"("id") ON DELETE CASCADE;
ALTER TABLE "LogisticsQuote" ADD CONSTRAINT fk_logisticsquote_supplier FOREIGN KEY ("supplierId") REFERENCES "LogisticsSupplier"("id") ON DELETE SET NULL;
ALTER TABLE "Approval" ADD CONSTRAINT fk_approval_flow FOREIGN KEY ("flowId") REFERENCES "ApprovalFlow"("id") ON DELETE SET NULL;
ALTER TABLE "Approval" ADD CONSTRAINT fk_approval_requester FOREIGN KEY ("requesterId") REFERENCES "User"("id") ON DELETE CASCADE;
ALTER TABLE "Approval" ADD CONSTRAINT fk_approval_currentapprover FOREIGN KEY ("currentApproverId") REFERENCES "User"("id") ON DELETE SET NULL;
ALTER TABLE "ApprovalHistory" ADD CONSTRAINT fk_approvalhistory_approval FOREIGN KEY ("approvalId") REFERENCES "Approval"("id") ON DELETE CASCADE;
ALTER TABLE "ApprovalHistory" ADD CONSTRAINT fk_approvalhistory_approver FOREIGN KEY ("approverId") REFERENCES "User"("id") ON DELETE CASCADE;
ALTER TABLE "Notification" ADD CONSTRAINT fk_notification_user FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE;
ALTER TABLE "Notification" ADD CONSTRAINT fk_notification_approval FOREIGN KEY ("approvalId") REFERENCES "Approval"("id") ON DELETE SET NULL;

-- 物流管理表

-- 订舱信息表
CREATE TABLE IF NOT EXISTS "ShippingBooking" (
  "id" TEXT PRIMARY KEY DEFAULT 'sbook_' || uuid_generate_v4(),
  "bookingNumber" TEXT UNIQUE NOT NULL,
  "projectId" TEXT NOT NULL,
  "piId" TEXT,
  "forwarderId" TEXT,
  "forwarderName" TEXT,
  "shippingLineId" TEXT,
  "shippingLineName" TEXT,
  "vesselName" TEXT,
  "voyageNumber" TEXT,
  "portOfLoading" TEXT NOT NULL,
  "portOfDischarge" TEXT NOT NULL,
  "placeOfReceipt" TEXT,
  "placeOfDelivery" TEXT,
  "etd" TIMESTAMP WITH TIME ZONE,
  "eta" TIMESTAMP WITH TIME ZONE,
  "actualDeparture" TIMESTAMP WITH TIME ZONE,
  "actualArrival" TIMESTAMP WITH TIME ZONE,
  "cargoDescription" TEXT,
  "totalPackages" INTEGER,
  "totalGrossWeight" DECIMAL(10,3),
  "totalNetWeight" DECIMAL(10,3),
  "totalVolume" DECIMAL(10,3),
  "containers" JSONB,
  "status" TEXT DEFAULT 'Draft',
  "attachments" JSONB,
  "notes" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE,
  FOREIGN KEY ("piId") REFERENCES "ProformaInvoice"("id") ON DELETE SET NULL
);

-- 提单表
CREATE TABLE IF NOT EXISTS "BillOfLading" (
  "id" TEXT PRIMARY KEY DEFAULT 'bl_' || uuid_generate_v4(),
  "blNumber" TEXT UNIQUE NOT NULL,
  "bookingId" TEXT NOT NULL,
  "projectId" TEXT NOT NULL,
  "type" TEXT NOT NULL,
  "shipper" JSONB NOT NULL,
  "consignee" JSONB NOT NULL,
  "notifyParty" JSONB,
  "placeOfReceipt" TEXT,
  "portOfLoading" TEXT NOT NULL,
  "portOfDischarge" TEXT NOT NULL,
  "placeOfDelivery" TEXT,
  "vesselName" TEXT,
  "voyageNumber" TEXT,
  "cargoDescription" TEXT NOT NULL,
  "marksAndNumbers" TEXT,
  "totalPackages" INTEGER NOT NULL,
  "packageType" TEXT,
  "totalGrossWeight" DECIMAL(10,3) NOT NULL,
  "totalVolume" DECIMAL(10,3),
  "containers" JSONB,
  "freightPayable" TEXT,
  "issueDate" TIMESTAMP WITH TIME ZONE,
  "issuePlace" TEXT,
  "issuedBy" TEXT,
  "status" TEXT DEFAULT 'Draft',
  "attachments" JSONB,
  "notes" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("bookingId") REFERENCES "ShippingBooking"("id") ON DELETE CASCADE,
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE
);

-- 商业发票表
CREATE TABLE IF NOT EXISTS "CommercialInvoice" (
  "id" TEXT PRIMARY KEY DEFAULT 'cin_' || uuid_generate_v4(),
  "invoiceNumber" TEXT UNIQUE NOT NULL,
  "projectId" TEXT NOT NULL,
  "piId" TEXT,
  "blId" TEXT,
  "seller" JSONB NOT NULL,
  "buyer" JSONB NOT NULL,
  "items" JSONB NOT NULL,
  "totalAmount" DECIMAL(15,2) NOT NULL,
  "currency" TEXT DEFAULT 'USD',
  "baseTotalAmount" DECIMAL(15,2) NOT NULL,
  "baseCurrency" TEXT DEFAULT 'CNY',
  "exchangeRate" DECIMAL(10,6) DEFAULT 7.0,
  "paymentTerms" TEXT,
  "deliveryTerms" TEXT,
  "incoterm" TEXT,
  "portOfLoading" TEXT,
  "portOfDischarge" TEXT,
  "vesselName" TEXT,
  "voyageNumber" TEXT,
  "issueDate" TIMESTAMP WITH TIME ZONE NOT NULL,
  "issuePlace" TEXT,
  "issuedBy" TEXT,
  "status" TEXT DEFAULT 'Draft',
  "attachments" JSONB,
  "notes" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE,
  FOREIGN KEY ("piId") REFERENCES "ProformaInvoice"("id") ON DELETE SET NULL,
  FOREIGN KEY ("blId") REFERENCES "BillOfLading"("id") ON DELETE SET NULL
);

-- 装箱单表
CREATE TABLE IF NOT EXISTS "PackingList" (
  "id" TEXT PRIMARY KEY DEFAULT 'pl_' || uuid_generate_v4(),
  "plNumber" TEXT UNIQUE NOT NULL,
  "invoiceId" TEXT NOT NULL,
  "projectId" TEXT NOT NULL,
  "packages" JSONB NOT NULL,
  "totalPackages" INTEGER NOT NULL,
  "totalGrossWeight" DECIMAL(10,3) NOT NULL,
  "totalNetWeight" DECIMAL(10,3) NOT NULL,
  "totalVolume" DECIMAL(10,3),
  "marksAndNumbers" TEXT,
  "issueDate" TIMESTAMP WITH TIME ZONE NOT NULL,
  "issuePlace" TEXT,
  "issuedBy" TEXT,
  "status" TEXT DEFAULT 'Draft',
  "attachments" JSONB,
  "notes" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("invoiceId") REFERENCES "CommercialInvoice"("id") ON DELETE CASCADE,
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE
);

-- 物流跟踪表
CREATE TABLE IF NOT EXISTS "ShippingTracking" (
  "id" TEXT PRIMARY KEY DEFAULT 'strk_' || uuid_generate_v4(),
  "bookingId" TEXT,
  "blId" TEXT,
  "projectId" TEXT NOT NULL,
  "eventType" TEXT NOT NULL,
  "eventDate" TIMESTAMP WITH TIME ZONE NOT NULL,
  "location" TEXT,
  "description" TEXT NOT NULL,
  "latitude" DECIMAL(10,8),
  "longitude" DECIMAL(11,8),
  "isImportant" BOOLEAN DEFAULT FALSE,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE,
  FOREIGN KEY ("bookingId") REFERENCES "ShippingBooking"("id") ON DELETE SET NULL,
  FOREIGN KEY ("blId") REFERENCES "BillOfLading"("id") ON DELETE SET NULL
);

-- 财务核销与利润管理表

-- 收付款核销记录表
CREATE TABLE IF NOT EXISTS "PaymentReconciliation" (
  "id" TEXT PRIMARY KEY DEFAULT 'precon_' || uuid_generate_v4(),
  "projectId" TEXT NOT NULL,
  "paymentInId" TEXT,
  "invoiceId" TEXT,
  "paymentOutId" TEXT,
  "purchaseOrderId" TEXT,
  "amount" DECIMAL(15,2) NOT NULL,
  "currency" TEXT DEFAULT 'CNY',
  "status" TEXT DEFAULT 'Reconciled',
  "difference" DECIMAL(15,2) DEFAULT 0,
  "differenceReason" TEXT,
  "reconciledBy" TEXT NOT NULL,
  "reconciledAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "notes" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE,
  FOREIGN KEY ("reconciledBy") REFERENCES "User"("id") ON DELETE CASCADE
);

-- 项目利润详细核算表
CREATE TABLE IF NOT EXISTS "ProjectProfitDetail" (
  "id" TEXT PRIMARY KEY DEFAULT 'ppd_' || uuid_generate_v4(),
  "projectId" TEXT NOT NULL,
  "totalRevenue" DECIMAL(15,2) DEFAULT 0,
  "revenue" JSONB NOT NULL,
  "totalCost" DECIMAL(15,2) DEFAULT 0,
  "costs" JSONB NOT NULL,
  "sampleCost" DECIMAL(15,2) DEFAULT 0,
  "purchaseCost" DECIMAL(15,2) DEFAULT 0,
  "shippingCost" DECIMAL(15,2) DEFAULT 0,
  "customsCost" DECIMAL(15,2) DEFAULT 0,
  "otherCost" DECIMAL(15,2) DEFAULT 0,
  "grossProfit" DECIMAL(15,2) DEFAULT 0,
  "netProfit" DECIMAL(15,2) DEFAULT 0,
  "profitMargin" DECIMAL(5,2) DEFAULT 0,
  "exchangeGainLoss" DECIMAL(15,2) DEFAULT 0,
  "baseCurrency" TEXT DEFAULT 'CNY',
  "calculatedAt" TIMESTAMP WITH TIME ZONE NOT NULL,
  "calculatedBy" TEXT NOT NULL,
  "status" TEXT DEFAULT 'Draft',
  "notes" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE,
  FOREIGN KEY ("calculatedBy") REFERENCES "User"("id") ON DELETE CASCADE
);

-- 异常处理表

-- 异常记录表
CREATE TABLE IF NOT EXISTS "Exception" (
  "id" TEXT PRIMARY KEY DEFAULT 'excp_' || uuid_generate_v4(),
  "exceptionNumber" TEXT UNIQUE NOT NULL,
  "projectId" TEXT NOT NULL,
  "type" TEXT NOT NULL,
  "severity" TEXT DEFAULT 'Medium',
  "sourceType" TEXT NOT NULL,
  "sourceId" TEXT NOT NULL,
  "title" TEXT NOT NULL,
  "description" TEXT NOT NULL,
  "responsibleParty" TEXT,
  "status" TEXT DEFAULT 'Open',
  "assignedTo" TEXT,
  "solution" TEXT,
  "actionTaken" TEXT,
  "impact" JSONB,
  "occurredAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "resolvedAt" TIMESTAMP WITH TIME ZONE,
  "closedAt" TIMESTAMP WITH TIME ZONE,
  "priority" TEXT DEFAULT 'Normal',
  "dueDate" TIMESTAMP WITH TIME ZONE,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE,
  FOREIGN KEY ("assignedTo") REFERENCES "User"("id") ON DELETE SET NULL
);

-- 异常处理历史表
CREATE TABLE IF NOT EXISTS "ExceptionHistory" (
  "id" TEXT PRIMARY KEY DEFAULT 'exch_' || uuid_generate_v4(),
  "exceptionId" TEXT NOT NULL,
  "action" TEXT NOT NULL,
  "from" TEXT,
  "to" TEXT,
  "performedBy" TEXT NOT NULL,
  "comments" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("exceptionId") REFERENCES "Exception"("id") ON DELETE CASCADE,
  FOREIGN KEY ("performedBy") REFERENCES "User"("id") ON DELETE CASCADE
);

-- 异常提醒表
CREATE TABLE IF NOT EXISTS "ExceptionReminder" (
  "id" TEXT PRIMARY KEY DEFAULT 'excr_' || uuid_generate_v4(),
  "exceptionId" TEXT NOT NULL,
  "remindAt" TIMESTAMP WITH TIME ZONE NOT NULL,
  "remindType" TEXT NOT NULL,
  "message" TEXT NOT NULL,
  "isSent" BOOLEAN DEFAULT FALSE,
  "sentAt" TIMESTAMP WITH TIME ZONE,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("exceptionId") REFERENCES "Exception"("id") ON DELETE CASCADE
);

-- RFQ 邮件跟踪管理表

-- RFQ 发送记录表
CREATE TABLE IF NOT EXISTS "RFQRecord" (
  "id" TEXT PRIMARY KEY DEFAULT 'rfq_' || uuid_generate_v4(),
  "projectId" TEXT NOT NULL,
  "rfqNumber" TEXT UNIQUE NOT NULL,
  "sentBy" TEXT NOT NULL,
  "sentAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "items" JSONB NOT NULL,
  "documents" JSONB,
  "currency" TEXT DEFAULT 'USD',
  "incoterm" TEXT,
  "portOfLoading" TEXT,
  "portOfDestination" TEXT,
  "status" TEXT DEFAULT 'Sent',
  "notes" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("projectId") REFERENCES "Project"("id") ON DELETE CASCADE,
  FOREIGN KEY ("sentBy") REFERENCES "User"("id") ON DELETE CASCADE
);

-- RFQ 供应商记录表
CREATE TABLE IF NOT EXISTS "RFQSupplierRecord" (
  "id" TEXT PRIMARY KEY DEFAULT 'rfqsup_' || uuid_generate_v4(),
  "rfqId" TEXT NOT NULL,
  "supplierId" TEXT NOT NULL,
  "sendStatus" TEXT DEFAULT 'Pending',
  "sendError" TEXT,
  "sentAt" TIMESTAMP WITH TIME ZONE,
  "replyStatus" TEXT DEFAULT 'NoReply',
  "repliedAt" TIMESTAMP WITH TIME ZONE,
  "replyContent" TEXT,
  "replyAttachments" JSONB,
  "quotation" JSONB,
  "notes" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("rfqId") REFERENCES "RFQRecord"("id") ON DELETE CASCADE,
  FOREIGN KEY ("supplierId") REFERENCES "Supplier"("id") ON DELETE CASCADE,
  UNIQUE ("rfqId", "supplierId")
);

-- 产品供应商关联表
CREATE TABLE IF NOT EXISTS "ProductSupplier" (
  "id" TEXT PRIMARY KEY DEFAULT 'psup_' || uuid_generate_v4(),
  "productId" TEXT NOT NULL,
  "supplierId" TEXT NOT NULL,
  "supplierPartNumber" TEXT,
  "unitPrice" DECIMAL(15,2) NOT NULL,
  "currency" TEXT DEFAULT 'CNY',
  "moq" INTEGER,
  "leadTime" INTEGER,
  "taxRate" DECIMAL(5,2) DEFAULT 0.0,
  "priority" INTEGER DEFAULT 0,
  "isPreferred" BOOLEAN DEFAULT FALSE,
  "isActive" BOOLEAN DEFAULT TRUE,
  "lastQuotedAt" TIMESTAMP WITH TIME ZONE,
  "quotationRef" TEXT,
  "notes" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("productId") REFERENCES "Product"("id") ON DELETE CASCADE,
  FOREIGN KEY ("supplierId") REFERENCES "Supplier"("id") ON DELETE CASCADE,
  UNIQUE ("productId", "supplierId")
);

-- 系统配置表

-- 系统配置表
CREATE TABLE IF NOT EXISTS "SystemSetting" (
  "id" TEXT PRIMARY KEY DEFAULT 'sysset_' || uuid_generate_v4(),
  "key" TEXT UNIQUE NOT NULL,
  "value" TEXT NOT NULL,
  "category" TEXT DEFAULT 'General',
  "description" TEXT,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 用户配置表
CREATE TABLE IF NOT EXISTS "UserSetting" (
  "id" TEXT PRIMARY KEY DEFAULT 'uset_' || uuid_generate_v4(),
  "userId" TEXT NOT NULL UNIQUE,
  "smtpHost" TEXT,
  "smtpPort" INTEGER,
  "smtpUser" TEXT,
  "smtpPass" TEXT,
  "smtpFrom" TEXT,
  "smtpSecure" BOOLEAN DEFAULT FALSE,
  "rfqEmailCompanyName" TEXT,
  "rfqEmailSubject" TEXT,
  "rfqEmailGreeting" TEXT,
  "rfqEmailIntro" TEXT,
  "rfqEmailClosing" TEXT,
  "rfqEmailSignature" TEXT,
  "rfqEmailFooter" TEXT,
  "language" TEXT DEFAULT 'zh',
  "timezone" TEXT DEFAULT 'Asia/Shanghai',
  "currency" TEXT DEFAULT 'CNY',
  "theme" TEXT DEFAULT 'light',
  "emailNotifications" BOOLEAN DEFAULT TRUE,
  "pushNotifications" BOOLEAN DEFAULT TRUE,
  "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE
);