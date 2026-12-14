The system catalog view **sys.sql_dependencies** is **deprecated**:

https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-sql-dependencies-transact-sql?view=sql-server-2017

Microsoft recommends using **sys.sql_expression_dependencies** in combination with the following DMFs:

- **sys.dm_sql_referenced_entities**

- **sys.dm_sql_referencing_entities**

For further details, see the Microsoft documentation:

- **sys.sql_expression_dependencies**: https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-sql-expression-dependencies-transact-sql?view=sql-server-2017

- **sys.dm_sql_referenced_entities**: https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-objects/sys-dm-sql-referenced-entities-transact-sql?view=sql-server-2017

- **sys.dm_sql_referencing_entities**: https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-objects/sys-dm-sql-referencing-entities-transact-sql?view=sql-server-2017