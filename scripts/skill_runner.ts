import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
  "id": "220",
  "slug": "dat-log-event-taxonomy-tracking",
  "title": "Designing Clean Product Analytics Event Taxonomies and Schemas",
  "description": "Designs consistent, versioned product analytics tracking plans using Object-Action naming conventions, typed event properties, and user/session identity resolution rules.",
  "category": "Data Analytics & Spreadsheets",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Product Surface & Journeys",
      "detail": "Core user flows (acquisition, onboarding, core action, billing) across Web/iOS/Android."
    },
    {
      "field": "Analytics Platform",
      "detail": "Target destination (PostHog, Amplitude, Mixpanel, Segment, BigQuery)."
    },
    {
      "field": "Key Questions",
      "detail": "Funnels, retention metrics, and feature adoption KPIs the tracking must answer."
    },
    {
      "field": "Privacy/PII Constraints",
      "detail": "GDPR/CCPA rules and prohibited fields (emails, raw tokens, credit cards)."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Establish Naming and Formatting Standards",
      "actions": [
        "Lock casing (snake_case), tense (past tense: object_actioned), and global context properties (platform, app_version, session_id).",
        "Define identity resolution rules: anonymous_id -> user_id alias/identify timing on login and signup."
      ]
    },
    {
      "stepTitle": "Map Core User Flows to Events",
      "actions": [
        "List the minimum viable set of events covering Acquisition, Activation, Engagement, Monetization, and Retention.",
        "Avoid redundant page-view/click clutter; track meaningful intent and server-verified state changes (e.g., order_completed from backend)."
      ]
    },
    {
      "stepTitle": "Specify Typed Event Properties",
      "actions": [
        "Define each property's name, data type (string, integer, float, boolean, iso_datetime), allowed enum values, and example.",
        "Separate event-level properties (plan_id, amount) from user-level traits (account_tier, signup_date)."
      ]
    },
    {
      "stepTitle": "Add Governance and QA Checks",
      "actions": [
        "Flag PII-sensitive fields to hash, redact, or exclude at the SDK/gateway level.",
        "Create a pre-release QA checklist for engineering to verify events fire once with valid property types."
      ]
    },
    {
      "stepTitle": "Version and Publish Schema Documentation",
      "actions": [
        "Assign semantic version tags to the tracking plan and document deprecated events with sunset dates.",
        "Generate sample JSON payloads for each core event to serve as automated contract tests."
      ]
    }
  ],
  "rules": [
    "Naming Pattern: <object>_<past_tense_verb> in lowercase snake_case (e.g., subscription_upgraded, report_exported).",
    "Source-of-Truth Rule: financial and billing events MUST be emitted server-side (not client-side) to avoid ad-blocker loss.",
    "Property Cardinality Guard: avoid putting dynamic IDs or free text inside event names."
  ],
  "pitfalls": [
    "Creating separate event names for every button color or screen position instead of using properties.",
    "Tracking revenue/purchase events only in frontend JavaScript where ad-blockers drop 15-30% of events.",
    "Logging unhashed email addresses, phone numbers, or tokens inside generic event properties."
  ],
  "checklist": [
    "Structured Tracking Plan table (Event Name, Trigger, Source [Client/Server], Properties, Types, Required).",
    "Global context properties and user identity resolution specification.",
    "PII redaction and governance rules.",
    "Engineering QA verification checklist for staging tests."
  ]
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
