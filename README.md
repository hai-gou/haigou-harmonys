# 嗨购 - HarmonyOS 客户端

基于 HarmonyOS ArkTS 开发的电商应用。

## 环境要求

- DevEco Studio 5.0+
- HarmonyOS SDK API 12+

## 快速开始

### 1. 配置后端地址

```bash
cp entry/src/main/ets/config/config.example.ets entry/src/main/ets/config/config.ets
```

编辑 `config.ets`，修改 `API_BASE_URL` 为你的后端服务地址。

### 2. 安装依赖

在 DevEco Studio 中打开项目，IDE 会自动安装 oh_modules 依赖。

### 3. 运行项目

连接设备或模拟器，点击运行。

## 项目结构

```
entry/src/main/ets/
├── api/           # API 请求封装
├── components/    # 可复用组件
├── config/        # 配置文件
├── model/         # 数据模型
├── pages/         # 页面
└── utils/         # 工具函数
```

## License

MIT
