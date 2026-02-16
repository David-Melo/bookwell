# Overview Diagram

```mermaid
graph TB
    subgraph "Client Applications"
        FE[Web/Mobile Apps<br/>Frontend]
    end
    
    subgraph "API Gateway"
        CADDY[Reverse Proxy<br/>SSL/HTTPS]
        HASURA[GraphQL API<br/>Real-time Subscriptions]
    end
    
    subgraph "Business Logic"
        API[Application Server<br/>Event Handlers & Logic]
        WORKER[Background Jobs<br/>Scheduled Tasks]
    end
    
    subgraph "Data Storage"
        PGHASURA[(Primary Database<br/>Bookings, Users, Tenants)]
        MONGO[(Document Store<br/>Unstructured Data)]
    end
    
    subgraph "Authentication"
        SUPERTOKENS[Auth Service<br/>User Sessions & JWT]
        PGAUTH[(Auth Database)]
    end
    
    subgraph "Workflows"
        TEMPORAL[Workflow Engine<br/>Long-running Tasks]
        PGTEMPORAL[(Workflow State)]
    end
    
    subgraph "External Services"
        SENDGRID[Email Platform<br/>Transactional Emails]
        DROPBOX[Cloud Storage<br/>Documents & Files]
    end
    
    FE -->|HTTPS Requests| CADDY
    CADDY -->|Route Traffic| HASURA
    HASURA -->|Read/Write| PGHASURA
    HASURA -->|Trigger Events| API
    HASURA -->|Validate JWT| SUPERTOKENS
    
    API -->|Query Data| HASURA
    API -->|Send Emails| SENDGRID
    API -->|Store Files| DROPBOX
    API -->|Schedule Jobs| TEMPORAL
    API -->|Document Data| MONGO
    
    WORKER -->|Execute Tasks| TEMPORAL
    TEMPORAL -->|Save State| PGTEMPORAL
    SUPERTOKENS -->|Store Sessions| PGAUTH
    
    style FE fill:#e1f5ff
    style HASURA fill:#4a90e2
    style API fill:#50c878
    style TEMPORAL fill:#ff6b6b
    style SUPERTOKENS fill:#ffd700
    style SENDGRID fill:#f4a460
    style DROPBOX fill:#4169e1 
```