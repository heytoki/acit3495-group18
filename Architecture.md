# ACIT3495 Project 2 - Group 18
 
## Architecture
 
```mermaid
flowchart LR
    user(["User<br/>(web browser)"])
    k6(["k6<br/>load test"])
    github[("GitHub repo<br/>heytoki/acit3495-group18")]
 
    subgraph aws["AWS Cloud"]
        elb["AWS Elastic Load Balancer<br/>Service: nginx · type LoadBalancer · :8080"]
 
        subgraph eks["Amazon EKS cluster"]
            nginx["nginx<br/>reverse proxy · :8080<br/>/enter/ → enter-data<br/>/show/ → show-results"]
 
            subgraph scaled["Autoscaled by HPA · 1 to 3 pods · target 50% CPU"]
                enter["enter-data<br/>Node.js · :3000<br/>log in, enter grades"]
                show["show-results<br/>Node.js · :3001<br/>log in, view statistics"]
            end
 
            auth["auth<br/>Python · :8000<br/>register / login, issues JWT"]
            analytics["analytics-service<br/>Python background worker<br/>runs every 5 s"]
 
            mysql[("MySQL 8.4 · :3306<br/>raw grades")]
            mongo[("MongoDB 8.0 · :27017<br/>grade statistics")]
 
            authpvc[/"auth-pvc<br/>users.json"/]
            mysqlpvc[/"mysql-pvc<br/>database files"/]
            mongopvc[/"mongo-pvc<br/>database files"/]
 
            hpa{{"HorizontalPodAutoscaler ×2"}}
            metrics["metrics-server"]
        end
    end
 
    user -->|HTTP| elb
    k6 -->|HTTP load| elb
    elb --> nginx
    nginx -->|/enter/| enter
    nginx -->|/show/| show
 
    enter -->|login / register| auth
    show -->|login / register| auth
    enter -->|INSERT grade| mysql
    analytics -->|"SELECT min, max, avg per course"| mysql
    analytics -->|upsert statistics| mongo
    show -->|read statistics| mongo
 
    auth --- authpvc
    mysql --- mysqlpvc
    mongo --- mongopvc
 
    metrics -.->|pod CPU usage| hpa
    hpa -.->|scale replicas| enter
    hpa -.->|scale replicas| show
    github -.->|"init container: git clone at pod start"| eks
 
    classDef external fill:#f3f4f6,stroke:#6b7280,color:#111827
    classDef aws fill:#fff7ed,stroke:#ea580c,color:#111827
    classDef app fill:#dbeafe,stroke:#2563eb,color:#111827
    classDef db fill:#dcfce7,stroke:#16a34a,color:#111827
    classDef storage fill:#fef9c3,stroke:#ca8a04,color:#111827
    classDef scaling fill:#f3e8ff,stroke:#9333ea,color:#111827
 
    class user,k6,github external
    class elb aws
    class nginx,enter,show,auth,analytics app
    class mysql,mongo db
    class authpvc,mysqlpvc,mongopvc storage
    class hpa,metrics scaling
 
    style aws fill:#fffaf5,stroke:#ea580c,stroke-width:2px,color:#9a3412
    style eks fill:#f8fafc,stroke:#2563eb,stroke-width:2px,color:#1e3a8a
    style scaled fill:#faf5ff,stroke:#9333ea,stroke-dasharray:5 5,color:#6b21a8
```
 