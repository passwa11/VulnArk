# 贡献指南

感谢你愿意为 VulnArk 做贡献。

## 开发与自测

- Linux/macOS：`./scripts/ci.sh`
- Windows PowerShell：`powershell -ExecutionPolicy Bypass -File .\\scripts\\ci.ps1`

## 提交规范

- 一个提交只做一件事，描述清晰
- 避免提交密钥、密码、token 等敏感信息
- 如涉及接口变更，同步更新前端与文档说明

## 提交流程

1. Fork 仓库并创建分支
2. 完成开发与自测
3. 提交变更并推送到你的分支
4. 创建 Pull Request，并说明背景、改动点与验证方式
