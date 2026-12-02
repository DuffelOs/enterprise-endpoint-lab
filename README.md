# Enterprise Desktop Support & Endpoint Management Lab

A hands-on home lab that recreates a small company's IT environment, from identity and endpoint management to ticketing, asset tracking, and cloud infrastructure, built with free and open-source tools.

> **Status:** 🚧 In progress: Phase 0 (setup). Sections marked *planned* are not built yet and will be updated as each phase is completed.

---

## Why I'm building this

I'm a Computer and Information Systems student at Illinois Institute of Technology (Distributed and Cloud Computing track). I want practical experience with the tools enterprise IT teams use every day: Active Directory, Group Policy, MDM, ITSM ticketing, asset management, and infrastructure as code. Each phase is documented with notes, screenshots, and troubleshooting runbooks so the work can be reviewed and reproduced.

This lab also feeds data into my earlier project, [service-desk-ticket-analysis](https://github.com/DuffelOs/service-desk-ticket-analysis) (SQL + Power BI).

---

## Planned architecture

```
                 Internet
                    │
            ┌───────┴────────┐
            │  Host PC (NAT) │  10.10.10.1 — default gateway
            │  Hyper-V       │  Docker: Fleet, Snipe-IT
            └───────┬────────┘
                    │  LabNet (internal switch, 10.10.10.0/24)
        ┌───────────┼───────────┐
        │           │           │
     DC01        WS-001      WS-002
  10.10.10.10   (DHCP)      (DHCP)
  AD DS, DNS,   Windows 11  Windows 11
  DHCP, GPO     Enterprise  Enterprise

  Cloud (planned): Azure VNet / NSG / VM / Storage / Log Analytics
                   deployed with Terraform via GitHub Actions
  SaaS: ServiceNow Personal Developer Instance (ITSM)
```

| Component | Value |
|---|---|
| Domain | `corp.duffel.lab` (NetBIOS `CORP`) |
| Domain controller | `DC01`, 10.10.10.10/24 |
| Clients | `WS-001`, `WS-002` |
| Virtual switch | `LabNet` (Internal + NAT) |

---

## Tech stack

| Area | Tools |
|---|---|
| Virtualization | Hyper-V |
| Identity & policy | Windows Server 2025, Active Directory, DNS, DHCP, Group Policy |
| Endpoints | Windows 11 Enterprise |
| Endpoint management (MDM) | Fleet (osquery) |
| Ticketing (ITSM) | ServiceNow |
| Asset management (ITAM) | Snipe-IT |
| Cloud | Microsoft Azure |
| Infrastructure as code / CI/CD | Terraform, GitHub Actions |
| Scripting | PowerShell 7 |
| Reporting | SQL, Power BI |

---

## Progress

- [ ] **Phase 0:** Setup: Hyper-V, `LabNet` virtual switch with NAT, tooling, repo *(in progress)*
- [ ] **Phase 1:** Active Directory domain: DC01, DNS, DHCP, OUs, bulk user script, domain-joined clients *(planned)*
- [ ] **Phase 2:** Group Policy: password/lockout, mapped drives, USB restrictions, BitLocker, file share permissions *(planned)*
- [ ] **Phase 3:** ServiceNow ITSM: incidents, SLAs, knowledge base, service catalog *(planned, ongoing)*
- [ ] **Phase 4:** Fleet endpoint management: agents, compliance policies, osquery, vulnerabilities *(planned)*
- [ ] **Phase 5:** Snipe-IT asset management: lifecycle, check-in/out, audits, MDM reconciliation *(planned)*
- [ ] **Phase 6:** Azure with Terraform and GitHub Actions CI/CD: RBAC, NSGs, tagging, budget alerts *(planned)*
- [ ] **Phase 7:** Automation and reporting: onboarding/offboarding scripts, API exports, Power BI *(planned)*
- [ ] **Phase 8:** Microsoft Intune trial *(optional)*
- [ ] **Phase 9:** Polish and documentation *(planned)*

---

## Repository structure

```
enterprise-endpoint-lab/
├── docs/
│   ├── architecture.md     # diagram + how the pieces connect
│   ├── phase-notes/        # what I learned in each phase
│   └── runbooks/           # troubleshooting write-ups (symptom → cause → fix)
├── scripts/                # PowerShell automation
├── gpo/                    # exported Group Policy reports
├── infra/                  # Terraform
├── .github/workflows/      # GitHub Actions pipelines
├── data/                   # sanitized CSV exports for reporting
└── screenshots/
```

---

## Runbooks

*Added as issues are solved during each phase.*

---

## Security note

This repo contains no passwords, API keys, tenant IDs, Terraform state, or real personal data. Secrets are excluded via `.gitignore` and stored in GitHub Secrets for CI/CD. All lab IP addresses are private (RFC 1918) and exist only inside the lab.