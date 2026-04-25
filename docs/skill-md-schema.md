# SKILL.md Schema 規範

> 基於 [microsoft/skills](https://github.com/microsoft/skills) 官方格式。

## 標準 Frontmatter

```yaml
---
name: skill-name                    # 必填：小寫連字號
description: 一句話描述用途          # 必填：用於 Agent 選擇 Skill
version: 1.0.0                      # 建議：語意化版本
license: MIT                        # 建議
sources:                            # 建議：引用來源
  - https://github.com/...
---
```

## 必要章節

1. **適用場景** — 何時用此 Skill（以及何時不用）
2. **核心操作** — 帶程式碼範例的主要能力
3. **安全注意** — Skill 特定的安全考量
4. **參考資料** — 連結到詳細文件

## 長度限制

- 每個 SKILL.md 最多 400 行
- 詳細範例放在 `examples/` 或 `references/`
- 保持主 SKILL.md 為決策指引，不是完整手冊

## 品質標準

- [ ] Frontmatter 完整
- [ ] 有明確的「何時用/何時不用」說明
- [ ] 所有程式碼範例可直接執行
- [ ] 有安全考量章節
- [ ] 在 400 行以內
