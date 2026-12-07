# Development of a Cross-Platform Warehouse System for Intelligent Analysis and Control of Inventory Movement

Автор: Жанғазы Жәнібек, ВТиПОук25-5

## Мәселе
Складтар мен дүкендерде тауар қалдықтары мен қозғалысын бақылау кезінде деректерді қолмен салыстыру уақыт алады және қателіктерге әкеледі. Жүйе тауар есебін, қалдықтарды көрсетуді және еркін сұрақтарға жауап беретін ИИ-чат-бот арқылы жедел талдауды біріктіреді.

## Акторлар
- Қойма / дүкен қызметкері (менеджер)
- Жүйе әкімшісі

## Талаптар
### Функционалдық
1. Жүйе тауар қалдықтарын және кіріс/шығыс қозғалысын SQLite базасында сақтап, көрсетуі керек.
2. Жүйе пайдаланушының еркін сұрақтарына деректер негізінде жауап беретін ИИ-чат-ботты ұсынуы керек.

### Функционалдық емес
1. Жүйе веб-интерфейс арқылы қолжетімді болып, сұраныстарды жылдам өңдеуі керек.

## Диаграммалар

### 1. Use Case
![Use Case](diagrams/01-usecase.png)

### 2. Class
![Class](diagrams/02-class.png)

### 3. Activity: ИИ-чат-бот арқылы тауар қалдығы мен қозғалысын сұрау
![Activity](diagrams/03-activity.png)
![Activity AI Chat](diagrams/03-activity-ai-chat.png)

### 4. Sequence: ИИ-чат-бот арқылы тауар қалдығы мен қозғалысын сұрау
![Sequence](diagrams/04-sequence.png)
![Sequence AI Chat](diagrams/04-sequence-ai-chat.png)

### 5. ER диаграммасы
![ER](diagrams/05-er.png)

Деректер қоры: [schema.sql](db/schema.sql), [queries.sql](db/queries.sql)

### 6. Архитектура (C4)
C4 диаграммалары жүйенің қандай бөліктерден тұратынын және олардың қалай өзара әрекеттесетінін көрсетеді.

**Context (1-деңгей):** Warehouse AI Inventory System, оның пайдаланушылары (Warehouse / Store Manager, System Administrator, Auditor) және сыртқы жүйе External LLM / AI API.
![Context](diagrams/05-c4-context.png)

**Container (2-деңгей):** Web Application (React), Backend REST API (FastAPI), AI Chatbot & Analytics Service (Python) және SQLite Database. Контейнерлер арасындағы байланыс HTTPS/JSON және SQL арқылы жүзеге асады.
![Container](diagrams/05-c4-container.png)

### 7. Интерфейс
Figma: https://www.figma.com/proto/EjiL5QUMd1ZX5TVzyUbPUi/Warehouse-System-Prototype?node-id=9-401&p=f&t=cPuGvvW2BOZHxiHG-1&scaling=contain&content-scaling=fixed&page-id=0%3A1&starting-point-node-id=9%3A401

![01-login](diagrams/ui/01-login.png)
![02-dashboard](diagrams/ui/02-dashboard.png)
![03-stock-list](diagrams/ui/03-stock-list.png)
![04-stock-movement](diagrams/ui/04-stock-movement.png)
![05-ai-chat](diagrams/ui/05-ai-chat.png)
![06-ai-forecast](diagrams/ui/06-ai-forecast.png)
![07-reports](diagrams/ui/07-reports.png)
![08-admin-users](diagrams/ui/08-admin-users.png)

### 8. Сапа
Тест-кейстер: [tests.md](docs/tests.md)

Жобалау үлгісі (Strategy), қауіпсіздік (STRIDE), өнімділік талаптары: [quality.md](docs/quality.md)

Үлгінің коды: [code/forecast_strategy.py](code/forecast_strategy.py)