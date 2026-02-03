-- Calculate the Average Order Amount of each country
select country, avg(quantityOrdered * priceEach) as Order_value
from classicmodels.customers c
inner join orders o on c.customerNumber = o.customerNumber
inner join orderdetails od on od.orderNumber = o.orderNumber
group by country;

-- Calculate sales value per productline
select productLine, sum(quantityOrdered * priceEach) as sales_value_per_productline
from classicmodels.orderdetails od
inner join products p on od.productCode = p.productCode
group by productLine;

-- list top 10 Products by sales
select productName, sum(quantityOrdered * priceEach) as sales_value_per_product
from classicmodels.orderdetails od
inner join products p on od.productCode = p.productCode
group by productName
order by sales_value_per_product desc
limit 10; 

-- Evalute the sales representative performance 
select e.firstName, e.lastName, sum(quantityOrdered * priceEach) as order_value
from classicmodels.employees e
inner join customers c on employeeNumber = salesRepEmployeeNumber and e.jobTitle = 'sales Rep'
inner join orders od on c.customerNumber = od.customerNumber
left join orderdetails odd on od.orderNumber =odd.orderNumber
group by e.firstName, e.lastName;

-- Calculate the average number of orders placed by each customer
select count(o.orderNumber)/count(distinct c.customerNumber)
from customers c
left join orders o on c.customerNumber = o.customerNumber;

-- Calculate the precentage of orders that were shipped on time
select sum(case when shippedDate <= requiredDate then 1 else 0 end)/ count(orderNumber) *100 as percent_on_time
from orders;

-- Calculate the profit margin for each product by subtracting the cost of goods sold (COGS) from the sales revenue
select productName, sum((priceEach * quantityOrdered) - (buyPrice * quantityOrdered)) as net_profit
from products p
inner join orderdetails o 
on p.productCode = o.productCode
group by productName;

-- segment customers based on thier total purchase amount
select *,
case when total_purchase_amount > 100000 then 'high value'
	 when total_purchase_amount between 50000 and 100000 then 'meduim vale'
     when total_purchase_amount < 50000 then 'low value'
else 'other' end as customer_segment
from
(select customerNumber, sum(priceEach * quantityOrdered) as total_purchase_amount
from orders o
inner join orderdetails od
on o.orderNumber = od.orderNumber
group by customerNumber)t1;

-- Identify frequently co-purchased products to understand cross-selling opportunities
select od.productCode, p.productName, od2.productCode, p2.productName, count(*) as purchased_together
from orderdetails od
inner join orderdetails od2
on od.orderNumber = od2.orderNumber and od.productCode <> od2.productCode
inner join products p
on od.productCode = p.productCode
inner join products p2
on od2.productCode = p2.productCode
group by od.productCode, p.productLine, od2.productCode, p2.productName
order by purchased_together desc;


