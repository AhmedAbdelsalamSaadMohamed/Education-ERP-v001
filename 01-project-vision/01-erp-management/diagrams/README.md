# ERP Management PlantUML Diagrams

These diagrams describe the approved target direction from the project charter.
Items marked `Pending decision` must be updated when the related charter decision
is approved.

| Order | Diagram | Purpose |
|---|---|---|
| 01 | `01-system-context.puml` | Provider-only ERP Management boundary and external systems |
| 02 | `02-actors-and-use-cases.puml` | Provider actor responsibilities and business use cases |
| 03 | `03-organization-hierarchy.puml` | Customer, tenant, and handover boundary (historical filename) |
| 04 | `04-module-dependencies.puml` | How later ERP modules depend on ERP Management |
| 05 | `05-tenant-onboarding-workflow.puml` | Provisioning, readiness, acceptance, and handover |
| 06 | `06-configuration-lifecycle.puml` | Subscription lifecycle (historical filename) |
| 07 | `07-authorization-sequence.puml` | Tenant/campus authorization for a protected request |
| 08 | `08-component-and-deployment.puml` | Oracle, ORDS, APEX, Flutter, and external services |
| 09 | `09-conceptual-domain-model.puml` | Provider commercial and operational entities |
| 10 | `10-physical-er-diagram.puml` | Physical Oracle `ERP_` tables and foreign-key relationships |

The school-owned organization hierarchy is maintained separately in
`../../03-organization-management/diagrams/01-organization-hierarchy.puml`.

Render one file with:

```powershell
plantuml 01-system-context.puml
```

Render all diagrams from this directory with:

```powershell
plantuml *.puml
```

PlantUML is not currently installed in the workspace environment, so generated
images are intentionally not committed yet.
