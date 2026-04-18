create database check_p
use check_p;
select*from projectgmc;
create table categories (
    category_code int primary key,
    category_name varchar(255),
    description varchar(255)
);
create table suppliers (
    supplier_id int primary key,
    company varchar(255),
    address varchar(255),
    city varchar(100),
    postal_code varchar(20),
    country varchar(100),
    phone varchar(50),
    fax varchar(50)
);
create table customers (
    customer_code int primary key,
    company varchar(255),
    address varchar(255),
    city varchar(100),
    postal_code varchar(20),
    country varchar(100),
    phone varchar(50),
    fax varchar(50)
);
create table employees (
    employee_id int primary key,
    reports_to int,
    last_name varchar(100),
    first_name varchar(100),
    position varchar(100),
    title varchar(100),
    birth_date date,
    hire_date date,
    salary decimal(10,2),
    commission decimal(10,2),

    foreign key (reports_to) references employees(employee_id)
);
create table products (
    product_ref int primary key,
    product_name varchar(255),
    supplier_id int,
    category_code int,
    quantity varchar(50),
    unit_price decimal(10,2),
    units_in_stock int,
    units_on_order int,
    unavailable int,

    foreign key (supplier_id) references suppliers(supplier_id),
    foreign key (category_code) references categories(category_code)
);
create table orders (
    order_id int primary key,
    customer_code int,
    employee_id int,
    order_date date,
    ship_date date,
    shipping_cost decimal(10,2),

    foreign key (customer_code) references customers(customer_code),
    foreign key (employee_id) references employees(employee_id)
);
create table order_details (
    order_id int,
    product_ref int,
    unit_price decimal(10,2),
    quantity int,
    discount decimal(5,2),

    primary key (order_id, product_ref),

    foreign key (order_id) references orders(order_id),
    foreign key (product_ref) references products(product_ref)
);
select 
    employee_id,
    first_name,
    last_name,
    datediff(year, birth_date, getdate()) as age,
    datediff(year, hire_date, getdate()) as seniority
from employees
where (salary + isnull(commission,0)) >= 8000
order by seniority desc;
select 
    product_ref,
    product_name,
    supplier_id,
    units_on_order,
    unit_price
from products
where quantity like '%bottle%'
and substring(product_name, 3, 1) = 't'
and supplier_id in (1,2,3)
and unit_price between 70 and 200
and units_on_order is not null;
select *
from customers
where country = (select country from suppliers where supplier_id = 1)
and city = (select city from suppliers where supplier_id = 1)
and right(postal_code,3) = (
    select right(postal_code,3)
    from suppliers
    where supplier_id = 1
);
select 
    order_id,

    case 
        when (unit_price * quantity) between 0 and 2000 then 0
        when (unit_price * quantity) between 2001 and 10000 then 5
        when (unit_price * quantity) between 10001 and 40000 then 10
        when (unit_price * quantity) between 40001 and 80000 then 15
        else 20
    end as new_discount_rate,

    case 
        when order_id between 10000 and 10999 then 'apply old discount rate'
        else 'apply new discount rate'
    end as note

from order_details
where order_id between 10998 and 11003;
select distinct 
    s.supplier_id
    s.company,
    s.address,
    s.phone
from suppliers s
join products p on s.supplier_id = p.supplier_id
join categories c on p.category_code = c.category_code
where c.category_name = ('beverages');
select c.customer_code
from customers c
left join orders o on c.customer_code = o.customer_code
left join order_details od on o.order_id = od.order_id
left join products p on od.product_ref = p.product_ref
left join categories cat on p.category_code = cat.category_code
where c.city = 'berlin'
and (cat.category_name = 'desserts' or cat.category_name is null)
group by c.customer_code
having count(cat.category_name) <= 1;
select 
    c.customer_code,
    c.company,
    c.phone,
    isnull(sum(od.unit_price * od.quantity),0) as total_amount,
    c.country
from customers c
left join orders o on c.customer_code = o.customer_code
left join order_details od on o.order_id = od.order_id
where c.country = 'france'
and month(o.order_date) = 4
and year(o.order_date) = 1998
and datepart(weekday, o.order_date) = 2
group by c.customer_code, c.company, c.phone, c.country;
select c.customer_code, c.company, c.phone
from customers c
where not exists (
    select *
    from products p
    where not exists (
        select *
        from orders o
        join order_details od on o.order_id = od.order_id
        where o.customer_code = c.customer_code
        and od.product_ref = p.product_ref
    )
);
select 
    c.customer_code,
    count(o.order_id) as number_of_orders
from customers c
left join orders o on c.customer_code = o.customer_code
where c.country = 'france'
group by c.customer_code;
select 
    sum(case when year(order_date) = 1996 then 1 else 0 end) as orders_1996,
    sum(case when year(order_date) = 1997 then 1 else 0 end) as orders_1997,
    sum(case when year(order_date) = 1997 then 1 else 0 end) -
    sum(case when year(order_date) = 1996 then 1 else 0 end) as difference
from orders;