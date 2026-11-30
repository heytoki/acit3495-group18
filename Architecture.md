# ACIT3495 Project 2 - Group 18
 
## Architecture
 
```
                       User (browser) / k6 load test
                                   |
                                   | http://localhost:8080
+----------------------------------|----------------------------------------+
| Docker (Kubernetes cluster)      v                                        |
|                       Service: nginx (LoadBalancer)                       |
|                                  |                                        |
|                                  v                                        |
|                           +-------------+                                 |
|                           |    nginx    |                                 |
|                           |    :8080    |                                 |
|                           +-------------+                                 |
|                    /enter/  |         | /show/                            |
|                             v         v                                   |
|      +--------------+  +------------+  +--------------+                   |
|      | auth   :8000 |<-| enter-data |  | show-results |                   |
|      | login / JWT  |  |   :3000    |  |    :3001     |                   |
|      +--------------+  +------------+  +--------------+                   |
|             |       ^         |          |       |                        |
|             |       +---------|----------+       |                        |
|             v                 | insert grades    | read stats             |
|        [auth-pvc]             v                  v                        |
|                        +------------+     +-------------+                 |
|                        |   MySQL    |     |   MongoDB   |                 |
|                        |   :3306    |     |   :27017    |                 |
|                        +------------+     +-------------+                 |
|                           |      ^          ^       |                     |
|                           |      |          |       |                     |
|                    [mysql-pvc]   |          |   [mongo-pvc]               |
|                                  |          |                             |
|                            +--------------------+                         |
|                            | analytics-service  |                         |
|                            | every 5s: reads    |                         |
|                            | grades, writes     |                         |
|                            | min/max/avg stats  |                         |
|                            +--------------------+                         |
|                                                                           |
|      metrics-server --> HPA --> scales enter-data and show-results        |
|                                 (1-3 pods, 50% CPU)                       |
|                                                                           |
|      Every pod: init container git clones this repo on startup            |
+---------------------------------------------------------------------------+
```
 