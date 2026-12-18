# Designing Clean Product Analytics Event Taxonomies and Schemas (Thiết kế hệ thống phân loại sự kiện (Event Taxonomy) và Schema phân tích sản phẩm)

> **Category / Danh mục:** Data Analytics & Spreadsheets | **Repository:** `vbc-official/dat-log-event-taxonomy-tracking` | **License:** MIT

- **EN:** Designs consistent, versioned product analytics tracking plans using Object-Action naming conventions, typed event properties, and user/session identity resolution rules.
- **VI:** **Thiết kế hệ thống phân loại sự kiện (Event Taxonomy) và Schema phân tích sản phẩm** - Thiết kế kế hoạch tracking nhất quán, có quản lý phiên bản theo quy ước đặt tên Đối tượng - Hành động, thuộc tính sự kiện định kiểu rõ ràng và quy tắc hợp nhất danh tính người dùng.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Designing Clean Product Analytics Event Taxonomies and Schemas** (**Thiết kế hệ thống phân loại sự kiện (Event Taxonomy) và Schema phân tích sản phẩm**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Setting up Segment, Amplitude, Mixpanel, PostHog, or GA4 tracking for a web or mobile product.
- Cleaning up chaotic legacy event logs with inconsistent names ('click_buy', 'PurchaseCompleted', 'buy_now').
- Defining tracking specs for engineers before launching a new feature.

**Sample Prompts (EN / VI):**
- *"Use `dat-log-event-taxonomy-tracking` to execute Designing Clean Product Analytics Event Taxonomies and Schemas for my current project."*
- *"Áp dụng skill `dat-log-event-taxonomy-tracking` (Thiết kế hệ thống phân loại sự kiện (Event Taxonomy) và Schema phân tích sản phẩm) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Designing Clean Product Analytics Event Taxonomies and Schemas."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Use a strict, consistent Object-Action naming convention (e.g., snake_case: checkout_started, order_completed) across all platforms.
- Keep event names broad and stable; put variations in event properties (e.g., button_location='hero', not hero_signup_clicked).
- Enforce explicit property types, required vs optional flags, and PII exclusion rules.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Product Surface & Journeys** | Core user flows (acquisition, onboarding, core action, billing) across Web/iOS/Android. |
| **Analytics Platform** | Target destination (PostHog, Amplitude, Mixpanel, Segment, BigQuery). |
| **Key Questions** | Funnels, retention metrics, and feature adoption KPIs the tracking must answer. |
| **Privacy/PII Constraints** | GDPR/CCPA rules and prohibited fields (emails, raw tokens, credit cards). |

**Sample JSON Payload (`input.json`):**
```json
{
  "Product Surface & Journeys": "<Core user flows (acquisition, onboarding, core a>",
  "Analytics Platform": "<Target destination (PostHog, Amplitude, Mixpanel>",
  "Key Questions": "<Funnels, retention metrics, and feature adoption>",
  "Privacy/PII Constraints": "<GDPR/CCPA rules and prohibited fields (emails, r>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Establish Naming and Formatting Standards
  - Lock casing (snake_case), tense (past tense: object_actioned), and global context properties (platform, app_version, session_id).
  - Define identity resolution rules: anonymous_id -> user_id alias/identify timing on login and signup.

### Step 2: Map Core User Flows to Events
  - List the minimum viable set of events covering Acquisition, Activation, Engagement, Monetization, and Retention.
  - Avoid redundant page-view/click clutter; track meaningful intent and server-verified state changes (e.g., order_completed from backend).

### Step 3: Specify Typed Event Properties
  - Define each property's name, data type (string, integer, float, boolean, iso_datetime), allowed enum values, and example.
  - Separate event-level properties (plan_id, amount) from user-level traits (account_tier, signup_date).

### Step 4: Add Governance and QA Checks
  - Flag PII-sensitive fields to hash, redact, or exclude at the SDK/gateway level.
  - Create a pre-release QA checklist for engineering to verify events fire once with valid property types.

### Step 5: Version and Publish Schema Documentation
  - Assign semantic version tags to the tracking plan and document deprecated events with sunset dates.
  - Generate sample JSON payloads for each core event to serve as automated contract tests.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Naming Pattern: <object>_<past_tense_verb> in lowercase snake_case (e.g., subscription_upgraded, report_exported).
- Source-of-Truth Rule: financial and billing events MUST be emitted server-side (not client-side) to avoid ad-blocker loss.
- Property Cardinality Guard: avoid putting dynamic IDs or free text inside event names.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Creating separate event names for every button color or screen position instead of using properties.
- [!] Tracking revenue/purchase events only in frontend JavaScript where ad-blockers drop 15-30% of events.
- [!] Logging unhashed email addresses, phone numbers, or tokens inside generic event properties.

### Verification Checklist
- [ ] Structured Tracking Plan table (Event Name, Trigger, Source [Client/Server], Properties, Types, Required).
- [ ] Global context properties and user identity resolution specification.
- [ ] PII redaction and governance rules.
- [ ] Engineering QA verification checklist for staging tests.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/dat-log-event-taxonomy-tracking.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\dat-log-event-taxonomy-tracking` (Windows) or `~/.gemini/config/plugins/dat-log-event-taxonomy-tracking` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/dat-log-event-taxonomy-tracking/` into `.agents/skills/dat-log-event-taxonomy-tracking` or `.claude/skills/dat-log-event-taxonomy-tracking`.

### Repository Layout / Cấu trúc tệp
```text
dat-log-event-taxonomy-tracking/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/dat-log-event-taxonomy-tracking/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
