Easy:

Medium:
1. 
WITH cte AS (SELECT Employee.salary, DENSE_RANK() OVER (ORDER BY Employee.salary DESC) AS dr
FROM Employee
)

SELECT (SELECT salary
FROM cte
WHERE dr = 2
LIMIT 1) AS "SecondHighestSalary"

Hard: 
1. WITH cte AS (SELECT Department.name AS "Department", 
Employee.name AS "Employee", 
Employee.salary AS "Salary", 
DENSE_RANK() OVER (PARTITION BY Department.name ORDER BY Employee.salary DESC) AS ds
FROM Employee
JOIN Department
ON Employee.departmentId = Department.id)

SELECT "Department", "Employee", "Salary"
FROM cte
WHERE ds <= 3