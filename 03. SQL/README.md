# 🕵️‍♂️ The FreshBasket Detective: Complete SQL Mastery (Zero-to-Hero Hinglish Edition)

![The FreshBasket Detective Banner](assets/freshbasket_banner.jpg)

> **No coding background? Zero tension!**  
> Yeh repository bilkul **step-by-step (spoon-feeding)** tarike se banayi gayi hai. Har cheez **simple Hinglish** mein hai, ek real-world Indian grocery delivery startup (**FreshBasket**) ki kahani ke saath—taaki koi bhi student bina confuse hue SQL seekh sake!

---

## 🪜 Step-by-Step: Shuru Kaise Karein? (Read This First!)

Agar aap pehli baar SQL use kar rahe ho, toh bas **neeche diye 4 steps** follow karo:

### Step 1: Repository Download Karo
* Upar green **`<> Code`** button par click karo → **`Download ZIP`** dabao → folder ko apne Desktop par extract kar lo.

### Step 2: MySQL Workbench Kholo
1. Apne computer par **MySQL Workbench** open karo (agar install nahi hai toh MySQL Community Installer se MySQL Server 8 + Workbench install karo).
2. Apne local connection (e.g. `Local instance MySQL80`) par click karke password daalo aur connect karo.

### Step 3: Database Setup Karo (Sirf 1 Click!)
1. MySQL Workbench mein upar menu se **`File`** → **`Open SQL Script...`** par click karo.
2. Is folder ke **`setup/`** folder ke andar jaao aur **`freshbasket_setup.sql`** select karo.
3. Upar **⚡ Lightning Bolt** icon (bina `I` wale icon) par click karo—ya keyboard par **`Ctrl + Shift + Enter`** dabao.
4. Neeche green ticks dikhne lagenge—**Done!** Aapka FreshBasket database ready hai!

### Step 4: Practice Kaise Karein?
1. Naya blank query tab kholo (`Ctrl + T`).
2. Sabse pehli line likho: `USE freshbasket;` aur **`Ctrl + Enter`** dabao.
3. Ab neeche diye table se **[Part 1: Foundations](guides/01_Part1_Foundations.md)** kholo.
4. Har question padho, khud query likh kar **`Ctrl + Enter`** se run karo, aur **Expected Rows** match karo.
5. Agar atak jaao, toh **`💡 Hint & Answer`** par click karke hint dekho!

> [!TIP]
> **Beginners ke liye 3 Golden Rules:**
> 1. **Har query ke end mein semicolon `;` lagao** — jaise English sentence ke end mein full stop `.` lagta hai.
> 2. **Run kaise karein?** Ek single query chalane ke liye cursor us query par rakho aur **`Ctrl + Enter`** dabao. Poori file chalane ke liye **`Ctrl + Shift + Enter`** dabao.
> 3. **Galti se darna mat!** Agar kabhi data gadbad ho jaaye, toh bas `setup/freshbasket_setup.sql` dobara run kar do—2 second mein sab pehle jaisa fresh ho jayega!

---

## 📁 Folder Structure (Kahan Kya Rakha Hai?)

| Folder / File | Isme kya hai? |
| :--- | :--- |
| **`README.md`** | Aap abhi yahan ho—shuru karne ki poori guide |
| **[`guides/`](guides/)** | **Part 1 se Part 9** tak saare Hinglish Story Guides (yahin se padhna hai!) |
| **[`setup/`](setup/)** | Database banane aur naye tables add karne ki `.sql` files |
| **[`answers/`](answers/)** | Reference ke liye poori `.sql` answer keys |
| **[`reference/`](reference/)** | Original PDF practice booklet |
| **[`assets/`](assets/)** | Images & visual assets |

---

## 🗺️ Poori Kahani Ka Roadmap (9 Parts · 460+ Missions)

```mermaid
flowchart LR
    P1["Part 1: Foundations\n(60 Missions)"] --> P2["Part 2: Functions & Grouping\n(90 Missions)"]
    P2 --> P3["Part 3: Joins, Subqueries & CTEs\n(56 Missions)"]
    P3 --> P4["Part 4: Window Functions\n(45 Missions)"]
    P4 --> P5["Part 5: Views & Indexes\n(48 Missions)"]
    P5 --> P6["Part 6: Procedures & Functions\n(45 Missions)"]
    P6 --> P7["Part 7: Triggers\n(36 Missions)"]
    P7 --> P8["Part 8: Transactions & Tuning\n(59 Missions)"]
    P8 --> P9["Part 9: Interview & Case Studies\n(25 Missions + Projects)"]
```

---

## 📚 Start Here: Part-by-Part Guides (Order Mein Padho!)

| Part | Story Chapter & Role | Pehle Kaunsi Setup File Chalani Hai? | Guide Link |
| :--- | :--- | :--- | :--- |
| **Part 1** | **Week 1: Foundations** *(60 Missions)* — `SELECT`, `WHERE`, `NULL`, `ORDER BY`, `INSERT/UPDATE/DELETE` | [`setup/freshbasket_setup.sql`](setup/freshbasket_setup.sql) | [📘 01_Part1_Foundations.md](guides/01_Part1_Foundations.md) |
| **Part 2** | **Week 2: Data Cleaning & Reports** *(90 Missions)* — Strings, Math, Dates, `CASE`, Regex, JSON, `GROUP BY` | `freshbasket_setup.sql` → [`setup/freshbasket_part2_setup.sql`](setup/freshbasket_part2_setup.sql) | [📗 02_Part2_Functions_Grouping.md](guides/02_Part2_Functions_Grouping.md) |
| **Part 3** | **Week 3: Connecting the Dots** *(56 Missions)* — `JOIN`, Subqueries, `UNION/INTERSECT/EXCEPT`, CTEs | `freshbasket_setup.sql` → [`setup/freshbasket_part3_setup.sql`](setup/freshbasket_part3_setup.sql) | [📙 03_Part3_Joins_Subqueries_CTEs.md](guides/03_Part3_Joins_Subqueries_CTEs.md) |
| **Part 4** | **Week 4: Growth & Analytics** *(45 Missions)* — `OVER`, `RANK`, `LAG/LEAD`, Running Totals, Streaks | `setup` → `part3_setup` → [`setup/freshbasket_part4_setup.sql`](setup/freshbasket_part4_setup.sql) | [📕 04_Part4_Window_Functions.md](guides/04_Part4_Window_Functions.md) |
| **Part 5** | **Week 5: Speed & Privacy** *(48 Missions + 8 Interview Qs)* — Views, `EXPLAIN`, 200k-row Indexes | `freshbasket_setup.sql` → [`setup/freshbasket_part5_setup.sql`](setup/freshbasket_part5_setup.sql) | [📓 05_Part5_Views_Indexes.md](guides/05_Part5_Views_Indexes.md) |
| **Part 6** | **Week 6: Automation Lab** *(45 Missions + 6 Interview Qs)* — Stored Procedures, Loops, Cursors, UDFs | `setup` → `part3_setup` → [`setup/freshbasket_part6_setup.sql`](setup/freshbasket_part6_setup.sql) | [📒 06_Part6_Procedures_Functions.md](guides/06_Part6_Procedures_Functions.md) |
| **Part 7** | **Week 7: Database Security Guard** *(36 Missions + 6 Interview Qs)* — MySQL, Postgres & SQL Server Triggers | `freshbasket_setup.sql` → [`setup/freshbasket_part7_setup.sql`](setup/freshbasket_part7_setup.sql) | [📔 07_Part7_Triggers.md](guides/07_Part7_Triggers.md) |
| **Part 8** | **Week 8: Scale & Concurrency** *(59 Missions)* — ACID Transactions, Two-Session Locking, Optimization, Partitioning | `freshbasket_setup.sql` → [`setup/freshbasket_part8_setup.sql`](setup/freshbasket_part8_setup.sql) | [📕 08_Part8_Transactions_Optimization_Partitioning.md](guides/08_Part8_Transactions_Optimization_Partitioning.md) |
| **Part 9** | **Final Arena: Interviews & Case Studies** *(25 Missions + Theory + Projects)* — Bank, Hospital, School, Bug Hunts | `freshbasket_setup.sql` → [`setup/freshbasket_part9_setup.sql`](setup/freshbasket_part9_setup.sql) | [🏆 09_Part9_Interview_Case_Studies.md](guides/09_Part9_Interview_Case_Studies.md) |

---

## ✅ Master Progress Tracker

- [ ] **Part 1:** Foundations (60/60)
- [ ] **Part 2:** Functions, `GROUP BY` & `HAVING` (90/90)
- [ ] **Part 3:** Joins, Subqueries, Set Operators & CTEs (56/56)
- [ ] **Part 4:** Window Functions (45/45)
- [ ] **Part 5:** Views & Indexes (48/48)
- [ ] **Part 6:** Stored Procedures & Functions (45/45)
- [ ] **Part 7:** Triggers (36/36)
- [ ] **Part 8:** Transactions, Query Optimization & Partitioning (59/59)
- [ ] **Part 9:** Interview Prep & Case Studies (25/25)
