
flowchart TB
    GH["GitHub Repository<br/>Terraform Configuration"]
    CI["GitHub Actions CI Pipeline<br/>Terraform Validate | TFLint | Checkov"]
    IAM["IAM Configuration<br/>GitHub OIDC Trust Policy<br/>Plan-Only Role Policy"]

    GH --> CI
    CI -. "Future AWS authentication" .-> IAM

    subgraph AWS["AWS Environment — Terraform Design (Not Deployed)"]
        subgraph VPC["Amazon VPC — 10.20.0.0/16"]
            IGW["Internet Gateway"]

            subgraph AZ1["Availability Zone 1"]
                PUB1["Public Subnet 1<br/>10.20.1.0/24"]
                PRIV1["Private Subnet 1<br/>10.20.11.0/24"]
            end

            subgraph AZ2["Availability Zone 2"]
                PUB2["Public Subnet 2<br/>10.20.2.0/24"]
                PRIV2["Private Subnet 2<br/>10.20.12.0/24"]
            end

            RT["Public Route Table<br/>Default route to IGW"]
            PRT["Private Route Tables<br/>No Internet default route"]

            SG["Security Groups<br/>ALB: HTTPS 443<br/>App: TCP 8080<br/>Database: TCP 5432"]

            IGW --> RT
            RT --> PUB1
            RT --> PUB2
            PRT --> PRIV1
            PRT --> PRIV2
        end

        subgraph MON["Logging and Encryption"]
            FL["VPC Flow Logs<br/>All Traffic"]
            CW["CloudWatch Log Group<br/>365-Day Retention"]
            KMS["AWS KMS<br/>Key Rotation Enabled"]
            FL --> CW
            KMS -. "Encrypts log data" .-> CW
        end

        VPC --> FL
    end

    subgraph FUTURE["Planned Application Resources — Not Yet Configured or Deployed"]
        ALB["Application Load Balancer"]
        APP["Application Compute"]
        DB["Database Service"]
        ALB --> APP --> DB
    end

    SG -. "Intended security boundaries" .-> FUTURE

    classDef configured fill:#d1fae5,stroke:#047857,color:#064e3b
    classDef planned fill:#fef3c7,stroke:#b45309,color:#78350f
    classDef automation fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a

    class VPC,IGW,PUB1,PUB2,PRIV1,PRIV2,RT,PRT,SG,FL,CW,KMS configured
    class ALB,APP,DB planned
    class GH,CI,IAM automation
