# Roadmap de Módulos (`ecel-modules`)

Este roadmap organiza a evolução das capacidades tecnológicas do catálogo `ecel-modules` sob a estratégia **Module-First Engineering**, de forma independente de LABs individuais.

> **Escopo de autorização:** este documento é de planejamento arquitetural. A inclusão de capacidades futuras no roadmap **não** autoriza o desenvolvimento ou publicação imediata de novos módulos nesta fase (Phase 02 — Module Engineering Framework & Lifecycle).

## Critérios de Priorização

Um módulo candidato só avança para design e implementação quando atende a pelo menos um dos vetores abaixo com benefício concreto de reúso, segurança, governança ou manutenção:

1. Capacidade fundacional exigida por múltiplas plataformas (LABs AWS/Azure/multicloud, projetos enterprise ECEL, AI Gateway Enterprise Platform, IDPs, Kubernetes/Microservices).
2. Contratos com requisitos elevados de segurança e conformidade (*Secure by Design*, *Least Privilege*, isolamento de rede, criptografia e auditoria).
3. Redução de duplicação e padronização de operação entre consumidores.

## Domínios Tecnológicos e Capacidades

| Domínio | Estado atual no catálogo | Capacidades candidatas para próximas ondas | Consumidores potenciais |
| --- | --- | --- | --- |
| **1. Networking and Connectivity** | Sem módulos publicados | AWS: `vpc`, subnets, route tables, NAT/VPC Endpoints; Azure: `vnet`, subnets, NSGs, Private Endpoints, Private DNS Zones | LABs multicloud, Kubernetes, AI Gateway, Enterprise Platforms |
| **2. Identity and Access Management** | Sem módulos standalone (roles internas acopladas a capacidades específicas) | AWS: IAM Roles/OIDC federation patterns, Permissions Boundaries; Azure: User-Assigned Managed Identity, federated credentials, RBAC scopes | Todos os consumidores AWS e Azure, IDPs |
| **3. Security and Governance** | Sem módulos publicados | AWS: KMS key com key policy mínima, Secrets Manager, WAFv2; Azure: Key Vault com RBAC e Private Endpoint, Defender/Policy baselines | AI Gateway Enterprise Platform, Enterprise Platforms, LABs |
| **4. Compute** | Sem módulos publicados | Padrões endurecidos de compute isolado quando houver necessidade arquitetural comprovada | Projetos enterprise e LABs específicos |
| **5. Containers and Kubernetes** | `azure/aks-cluster` (`CLOUD VALIDATED`, `v0.6.0`) | AWS: `ecr-repository`, `eks-cluster` (composable, sem monolito); Azure: `acr-registry`, evolução Nível 5 (`ENTERPRISE READY`) de `aks-cluster` | Projetos Kubernetes & Microservices, AI Gateway, IDPs |
| **6. Serverless** | `aws/lambda-function`, `azure/function-app-flex` | Evolução compatível de runtimes, VPC/VNet hardening (incl. avaliação futura de Private Endpoint e `public_network_access_enabled = false` no `function-app-flex` com backward compatibility) e observabilidade | AWS-001, AZURE-001, futuros LABs e serviços event-driven |
| **7. API Management** | `aws/http-api-lambda`, `azure/apim-consumption-api`, `azure/apim-standard-v2` (`CONTRACT VALIDATED`, `v0.7.0` candidata) | Padrões adicionais de gateway (JWT/OIDC authorizers, throttling avançado, private integration) | AWS-001, AZURE-001, DCEP, AI Gateway Enterprise Platform |
| **8. Edge and Content Delivery** | Sem módulos publicados | CloudFront / Azure Front Door com TLS estrito e proteção de origem | Frontends enterprise, IDPs, LABs web |
| **9. Messaging and Event-Driven Architecture** | `aws/work-queue`, `aws/eventbridge-sqs-route`, `azure/event-grid-servicebus` | SNS/SQS fan-out, EventBridge Scheduler, Service Bus Topics/Subscriptions | AWS-001, AZURE-001, arquiteturas assíncronas |
| **10. Databases and Storage** | `aws/dynamodb-table`, `azure/cosmos-sql-serverless` | S3 bucket endurecido, Azure Storage Account endurecida, PostgreSQL gerenciado / vector-ready | LABs de dados, AI and Data Platforms, Enterprise Platforms |
| **11. Observability and Operations** | `aws/dlq-alarm`, `azure/log-analytics-app-insights` | Dashboards, alertas compostos, diagnostic settings padronizados e OpenTelemetry collectors | Todos os domínios do catálogo |
| **12. AI and Data Platforms** | Sem módulos publicados | Componentes de infraestrutura para AI Gateway Enterprise Platform, endpoints privados de inferência, vector stores e governança de quotas | AI Gateway Enterprise Platform, projetos de AI Engineering |

## Ondas Futuras Sugeridas (Pós-Phase 02)

A primeira onda prioriza necessidades reais do **ECEL — AI Gateway Enterprise Platform** (Networking, Identity, Security, Containers/Kubernetes e AI Platforms), avançando por dependências reais sem exigir a conclusão integral de uma categoria ou provedor antes de iniciar outra. A implementação futura de `AKS` e `EKS` não depende da existência de LABs específicos.

1. **Onda de Fundações (Networking, IAM & Security):** VPC, VNet, Subnets, NSG/Security Groups, Private Endpoints, VPC Endpoints, Private DNS, IAM/Managed Identity, KMS, Key Vault.
2. **Onda de Containers & Registries:** ECR, ACR, EKS, AKS (com separação clara entre cluster, node pools e identidade).
3. **Onda de AI & Enterprise Platforms:** componentes de suporte ao AI Gateway Enterprise Platform, storage endurecido e observabilidade transversal.
