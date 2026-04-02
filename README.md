# Bicep — Azure Endpoint Infrastructure

Three Bicep modules that together deploy a production-ready monitoring and automation stack on Azure.

## Files

| File | What it deploys |
|---|---|
| `main.bicep` | Subscription-scoped root: creates resource group, calls the two modules below |
| `log-analytics.bicep` | Log Analytics workspace + Data Collection Rule with AVD-specific perf counters and FSLogix event logs |
| `deploy-automation-runbook.bicep` | Automation Account, PowerShell 7.2 runtime environment, runbook, daily schedule, and job schedule |

## What it shows
- Subscription-scoped Bicep with module composition
- `uniqueString()` for deterministic resource naming
- Data Collection Rule with AVD-specific performance counters (`Terminal Services\*`, `User Input Delay\*`) and FSLogix event log queries
- Automation Account with PowerShell 7.2 Runtime Environment, `publishContentLink` runbook deployment, and parameterised job schedules
- Clean separation of concerns across modules

## Part of a larger solution
These modules are extracted from a full **Azure Virtual Desktop operations platform** deployed with `azd` (Azure Developer CLI). The complete IaC stack includes Cosmos DB, SignalR, Key Vault, managed identity RBAC assignments, and post-deploy scripts to associate the DCR with session hosts.

## Stack
`Bicep` · `Azure Resource Manager` · `Log Analytics` · `Data Collection Rules` · `Azure Automation` · `App Service` · `Azure Developer CLI (azd)`
