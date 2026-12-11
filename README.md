# Schema Dependency & Deadlock Analyzer

A Java tool that reads an SQL file, finds the foreign-key relationships between tables, and detects **circular dependencies** (for example, `employees` needs `departments` and `departments` needs `employees`).

It is written in plain Java, with a hand-written SQL parser, no external libraries, and a custom array-based queue.

## The problem

Tables in a database depend on each other through foreign keys. If table A references table B and B references A, neither can be created or dropped first. This is a **circular wait**, the same idea as a deadlock.

This tool checks the schema, not a live database. It tells you:

- the order in which tables can be safely processed, or
- which tables are stuck in a circular dependency.

## How it works

1. **Read tables:** scan the file and collect every table name from `CREATE TABLE`.
2. **Build the graph:** each table becomes a `Node`. Each foreign key (from `CREATE TABLE` or `ALTER TABLE`) becomes an `Edge` pointing from the child table to the table it references.
3. **Topological sort (Kahn's algorithm):**
   - Count the in-degree of every node.
   - Put nodes with in-degree 0 into the queue.
   - Remove a node, decrease the in-degree of its neighbours, and queue any that reach 0.
4. **Detect cycles:** if some nodes are never processed, they are part of (or blocked by) a circular dependency and are reported.

Time complexity of the sort itself: **O(V + E)**.

### Parser features

- Handles multi-line statements
- Ignores `--` and `#` comment lines
- Works with mixed-case SQL
- Supports foreign keys added with `ALTER TABLE`
- Picks up **multiple foreign keys** in a single statement

## Project structure

```
SQLParser.java        main program (Node, Edge, Queue, parser, sort)
check.sql             20-table e-commerce schema (contains one self-reference)
query.sql             employees / departments circular example
no_cycle.sql          school schema with no cycle
multiple_cycles.sql   two separate circular dependencies
```

## How to run

Requires JDK 17 or later.

```bash
javac SQLParser.java
java SQLParser
```

When asked, enter the SQL file name:

```
Enter fileName: query.sql
```

## Sample outputs

### `no_cycle.sql`: no circular dependency

```
Tables sorted in Dependency order with least dependency first are:
grades
enrollments
students
courses
teachers
```

Tables that nothing references come first. This is a safe **drop order**. Reverse it to get a safe create order.

### `query.sql`: one circular dependency

```
CYCLE DETECTED !
Tables in cyclic dependency are: employees departments
Use Alter Statements to fix !
```

### `multiple_cycles.sql`: two circular dependencies

```
Enqueued: notes
CYCLE DETECTED !
Tables in cyclic dependency are: employees departments orders invoices shipments
Use Alter Statements to fix !
```

`notes` is processed normally. The other five tables are stuck in two separate cycles:

- `employees <-> departments`
- `orders -> invoices -> shipments -> orders`

### `check.sql`: self-reference

The `categories` table references itself through `ParentCategoryID`, so it is reported as a cycle.

## Dependency graphs

Arrows go from the child table to the table it references. Red marks a circular dependency.

| `check.sql` | `query.sql` |
|---|---|
| ![check graph](docs/graph_check_sql.png) | ![query graph](docs/graph_query_sql.png) |

## How to fix a reported cycle

Create the tables without the foreign key that closes the loop, then add it afterwards:

```sql
ALTER TABLE departments
ADD CONSTRAINT hod_fk
FOREIGN KEY (hod) REFERENCES employees(id);
```

## Known limitations

- The cycle report lists every table that could not be processed. Tables that only depend on a cycle can appear in the list, and separate cycles are not shown separately.
- Foreign keys are found by text matching. Unusual SQL formatting may not be parsed correctly.
- Table lookup uses a list scan, so building edges is slower than it could be. A `HashMap` would make lookup O(1).
- Comments are only skipped when they take a whole line.

## Possible improvements

- Use a `HashMap` for table lookup
- Print each cycle separately
- Support more SQL dialects and quoted table names
- Output a creation order instead of only a drop order

## Author

Sahil Mangtani, Computer Engineering, Thadomal Shahani Engineering College
