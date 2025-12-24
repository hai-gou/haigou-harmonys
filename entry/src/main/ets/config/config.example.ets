/**
 * 应用配置模板
 *
 * 使用说明：
 * 1. 复制此文件为 config.ets
 * 2. 修改 API_BASE_URL 为你的后端地址
 * 3. config.ets 已被 .gitignore 忽略，不会提交到 Git
 */

// API 基础地址 - 修改为你的后端服务地址
// 本地开发示例: "http://192.168.x.x:3000/"
// 生产环境示例: "https://api.example.com/"
export const API_BASE_URL = "http://localhost:3000/"

// 请求超时时间 (毫秒)
export const API_TIMEOUT = 3000
