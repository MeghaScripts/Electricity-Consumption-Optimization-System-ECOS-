# ⚡ ECOS — Electricity Consumption Optimization System
## Complete Setup Guide

---

## 📦 What's Inside This Project

```
ECOS/
├── pom.xml                          ← Maven build file
├── sql/
│   └── ecos_database.sql            ← Run this FIRST in MySQL
└── src/main/
    ├── java/com/ecos/
    │   ├── dao/        ← Database Access (UserDAO, ApplianceDAO, etc.)
    │   ├── engine/     ← RulesEngine (AI suggestion logic)
    │   ├── model/      ← Data models (User, Appliance, etc.)
    │   ├── servlet/    ← HTTP controllers
    │   └── util/       ← DBConnection, TariffCalculator, PasswordUtil
    └── webapp/
        ├── WEB-INF/web.xml
        ├── css/style.css
        ├── index.jsp
        └── pages/      ← All JSP pages
```

---

## ✅ Prerequisites (Install These First)

| Tool | Version | Download |
|------|---------|----------|
| Java JDK | 17+ | https://adoptium.net |
| Apache Tomcat | 10.1+ | https://tomcat.apache.org |
| MySQL Server | 8.0+ | https://dev.mysql.com/downloads |
| Maven | 3.8+ | https://maven.apache.org |
| VS Code | Latest | https://code.visualstudio.com |

### VS Code Extensions to Install:
- **Extension Pack for Java** (Microsoft)
- **Tomcat for Java** (Wei Shen)
- **MySQL** (cweijan)
- **Maven for Java** (Microsoft)

---

## 🗄️ STEP 1 — Setup MySQL Database

1. Open MySQL Workbench or any MySQL client
2. Connect to your MySQL server (default: root / root)
3. Open file: `sql/ecos_database.sql`
4. Run the entire file (Ctrl+Shift+Enter)
5. You should see: `ECOS Database setup complete!`

Or via command line:
```bash
mysql -u root -p < sql/ecos_database.sql
```

---

## ⚙️ STEP 2 — Configure Database Connection

Open this file:
```
src/main/java/com/ecos/util/DBConnection.java
```

Change these 3 lines to match your MySQL:
```java
private static final String URL      = "jdbc:mysql://localhost:3306/ecos_db?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
private static final String USER     = "root";       // ← your MySQL username
private static final String PASSWORD = "root";       // ← your MySQL password
```

---

## 🔨 STEP 3 — Build the Project

Open terminal in VS Code (Ctrl+`) and run:
```bash
cd ECOS
mvn clean package -DskipTests
```

This creates: `target/ECOS.war`

---

## 🚀 STEP 4 — Deploy to Tomcat

### Option A: Using VS Code Tomcat Extension
1. Install "Tomcat for Java" extension
2. In VS Code, press `Ctrl+Shift+P` → `Tomcat: Add Tomcat Server`
3. Browse to your Tomcat installation folder
4. Right-click `ECOS.war` in Explorer → `Deploy WAR to Tomcat Server`
5. Open browser: `http://localhost:8080/ECOS`

### Option B: Manual Tomcat Deploy
1. Copy `target/ECOS.war` to `[TOMCAT_HOME]/webapps/`
2. Start Tomcat: `[TOMCAT_HOME]/bin/startup.bat` (Windows) or `startup.sh` (Mac/Linux)
3. Open browser: `http://localhost:8080/ECOS`

### Option C: Maven Tomcat Plugin
```bash
mvn tomcat7:run
```
Open: `http://localhost:8080/ECOS`

---

## 🔑 STEP 5 — Login & Test

Open: **http://localhost:8080/ECOS**

| Role  | Email | Password |
|-------|-------|----------|
| Admin | admin@ecos.com | admin123 |
| User  | rahul@ecos.com | password123 |
| User  | priya@ecos.com | password123 |

---

## 🗺️ Application Pages

| URL | Description |
|-----|-------------|
| `/ECOS/login` | Login page |
| `/ECOS/register` | Register new user |
| `/ECOS/dashboard` | Main dashboard with charts |
| `/ECOS/appliances` | Manage appliances |
| `/ECOS/usage` | Log energy usage |
| `/ECOS/billing` | Bill prediction + simulator |
| `/ECOS/optimize` | AI suggestions |
| `/ECOS/report` | Monthly reports |
| `/ECOS/admin` | Admin panel (admin only) |
| `/ECOS/logout` | Logout |

---

## 🐞 Common Issues & Fixes

### ❌ "Communications link failure"
→ MySQL not running. Start MySQL service.
→ Check username/password in DBConnection.java

### ❌ "ClassNotFoundException: com.mysql.cj.jdbc.Driver"
→ Maven didn't download drivers. Run: `mvn dependency:resolve`

### ❌ "HTTP 404" on Tomcat
→ WAR not deployed. Check `webapps/` folder has `ECOS.war`
→ Tomcat version must be 10.1+ (for Jakarta EE 9+)

### ❌ "Cannot find symbol: jakarta.servlet"
→ You're using Tomcat 9 (uses `javax.servlet`).
→ Either upgrade to Tomcat 10+, OR change all `jakarta.servlet` imports to `javax.servlet` in all servlet files.

### ❌ Charts not showing
→ Internet connection needed (Chart.js loads from CDN)
→ Or download Chart.js and put in `webapp/js/` folder

---

## 🏗️ Architecture Summary

```
Browser (JSP + CSS + Chart.js)
    ↕ HTTP
Tomcat Server (Servlet Container)
    ↕ Java
Servlet Layer  →  DAO Layer  →  MySQL DB
    ↕
Engine Layer (RulesEngine + TariffCalculator)
```

**Design Pattern:** MVC (Model-View-Controller)
- Model    → `model/` package (User, Appliance, Billing...)
- View     → `webapp/pages/*.jsp`
- Controller → `servlet/` package

---

## 💡 Key Features Summary

| Feature | Implementation |
|---------|---------------|
| Bill Prediction | TariffCalculator.java — weighted moving average + slab pricing |
| Peak Detection | Hours 18-22 flagged automatically on usage log |
| Energy Score | RulesEngine.computeEnergyScore() — 0-100 composite score |
| Smart Suggestions | RulesEngine.evaluate() — 10 rule conditions checked |
| Slab Tariff | Indian BESCOM model: 5 slabs from ₹3.15 to ₹8.10/unit |
| Role Based Access | Admin/User roles, session-managed |
| Charts | Chart.js v4 — Bar, Line, Donut charts |

---

## 🚀 Future Enhancements

1. **JavaMail** — Email alerts when bill crosses ₹2000
2. **PDF Export** — iText library for bill PDF download
3. **REST API** — For mobile app integration
4. **IoT Integration** — Real-time smart meter data
5. **ML Model** — Weka library for better prediction
6. **Carbon Footprint** — kWh → CO₂ calculator
7. **Anomaly Detection** — Spike alerts

---

## 👨‍💻 Built With

- Java 17 | JSP | Servlets | JDBC
- MySQL 8 | Apache Tomcat 10
- Chart.js 4 | Custom CSS
- Maven Build System

**ECOS v1.0 — Built for Final Year Project Submission**
