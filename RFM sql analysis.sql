CREATE TABLE RFM_table (
    "Customer ID"  NUMBER,
    Recency  NUMBER,
    Frequency  NUMBER,
    Monetary  NUMBER,
    "cluster"  NUMBER,
    Average_Transaction  NUMBER,
    lifespan_days NUMBER,
    lifespan_months  NUMBER,
    CLV NUMBER,
    Customer_Segment  VARCHAR2(50)
);

//Returning the total number of customers
select count("Customer ID") as "Total number of Customers"
from RFM_table;

//Total Sales of the retailer
select round(sum(Monetary),3) as "Total Sales"
from RFM_table;

//Returning the average values of recency, frequency and monetary
select round(avg(Recency),2) as "Average Recency", round(avg(Frequency),2) as "Average Frequency", round(avg(Monetary),2) as "Average Monetary"
from RFM_table;

//CLV values statistics
select round(avg(CLV),2) as "Average CLV value", max(CLV) as "Maximum CLV value", min(CLV) as "Minimum CLV value"
from RFM_table;

//average lifespan of customers
select round(avg(lifespan_days),3) as "Average Lifespan"
from RFM_table;

//top 20 customers with high lifespan in months
select * from rfm_table
order by lifespan_months desc
fetch first 20 rows only;

//top 20 customers with highest CLV values
select * from RFM_table
order by CLV desc 
fetch first 20 rows only;

//top 20 customers with highest frequency in purchasing products
select * from RFM_table
order by Frequency desc
fetch first 20 rows only;

//total number of customers with recency value greater than 300
select count(*)as Customer_Recency_GT_Than_300 
from RFM_table
where Recency>300;

//top 20 customers with highest recency values
select * from RFM_table
where Recency>300
order by Recency desc
fetch first 20 rows only;

alter table RFM_table rename column "Customer ID" to customer_id;

//top 20 premium customers with highest clv values
select * from rfm_Table 
where "cluster"=2 
order by clv desc
fetch first 20 rows only;

//Analyzing the distribution of customers based upon their segments
select Customer_Segment, count(*) as "Number of Customers"
from RFM_table
group by Customer_Segment
order by "Number of Customers" desc;

//Revenue contribution by each segment
select Customer_Segment, round(sum(Monetary),2) as Total_Amount
from RFM_table
group by Customer_Segment
order by Total_Amount desc;

//average transaction values of each segment
select customer_Segment, round(avg(average_transaction),2) as "Average Transaction"
from rfm_table
group by customer_Segment
order by "Average Transaction" desc;

//average frequency and recency values for each segment
select customer_segment, round(avg(Frequency),2) as "Average Frequency", round(avg(Recency),2) as "Average Recency"
from rfm_table
group by customer_segment;

//average lifespan in days and months for each segment
select customer_segment, round(avg(lifespan_days),2) as "Average lifespan in days", round(avg(lifespan_months),2) as "Average lifespan in months"
from rfm_table
group by customer_segment;

// pl/sql to accept the user input for customer id and displayng their details
create or replace function customer_details(
p_cust_id in number
)
return varchar2
is details varchar2(4000);
begin
 select 'Customer ID: ' || customer_id || CHR(10) ||
        'Recency: ' || Recency || CHR(10) ||
        'Frequency: ' || Frequency || CHR(10) ||
        'Monetary: ' || Monetary || CHR(10) ||
        'Cluster: ' || "cluster" || CHR(10) ||
        'Average Transaction: ' || Average_Transaction || CHR(10) ||
        'Lifespan (Days): ' || lifespan_days || CHR(10) ||
        'Lifespan (Months): ' || lifespan_months || CHR(10) ||
        'CLV: ' || CLV || CHR(10) ||
        'Customer Segment: ' || Customer_Segment
         into details
         from rfm_table
         where customer_id = p_cust_id;
         return details;
exception
    when NO_DATA_FOUND then
        return  'No customer with ID: ' || p_cust_id;
end Customer_Details;
/

//calling the customer_details fucntion
set serveroutput on;
declare
    output varchar2(4000);
    cust  number;
begin
    cust := &customer_id_between_12346_and_18287; 
    output := customer_details(cust);
    dbms_output.put_line('customer details:');
    dbms_output.put_line(output);
end;
/

//pl/sql to return the segment to which a given customer belongs to
create or replace function get_segment (
    p_cust_id in number
)
return varchar2
is
    c_segment varchar2(400);
begin
    select customer_segment
    into c_segment
    from rfm_table
    where customer_id = p_cust_id;

    return c_segment;

exception
    when no_data_found then
        return 'no customer with id: ' || p_cust_id;
end;
/

//calling the segment function
set serveroutput on;
declare
    result varchar2(400);
    cust   number;
begin
    cust := &customer_id_between_12346_and_18287;
    result := get_segment(cust);
    dbms_output.put_line('customer belongs to the segment: ' || result);
end;
/

//pl/sql to only view the r,f,m values
create or replace function rfm(
p_cust_id in number
)
return varchar2
is details varchar2(4000);
begin
 select 'Customer ID: ' || customer_id || CHR(10) ||
        'Recency: ' || Recency || CHR(10) ||
        'Frequency: ' || Frequency || CHR(10) ||
        'Monetary: ' || Monetary || CHR(10) 
         into details
         from rfm_table
         where customer_id = p_cust_id;
         return details;
exception
    when NO_DATA_FOUND then
        return  'No customer with ID: ' || p_cust_id;
end;
/

//calling the rfm function
declare
    output varchar2(4000);
    cust  number;
begin
    cust := &customer_id_between_12346_and_18287; 
    output := rfm(cust);
    dbms_output.put_line('customer details:');
    dbms_output.put_line(output);
end;
/

//pl/sql to calculate clv value
create or replace function calc_clv (
    p_frequency in number,
    p_monetary in number,
    p_lifespan_month in number
)
return number
is v_clv number;
begin
    v_clv := p_frequency * p_monetary * p_lifespan_month;
    return v_clv;
exception
    when value_error then
        return null;
    when others then
        return null;
end;
/

//calling the calc_clv function
declare
    f number;
    m number;
    l number;
    result number;
begin
     f := &frequency ;
     m := &monetary ;
     l := &lifespan_in_months ;
    result := calc_clv( f, m, l);
    dbms_output.put_line('calculated clv: ' || result);
end;
/

//implementing cursor for loop to display top 20 customers with highest clv values
begin
 for r in (
  select customer_id, clv
  from rfm_table
  order by clv desc
  fetch first 20 rows only
  )
  loop
   dbms_output.put_line( 'customer id: ' || r.customer_id ||'   clv: ' || r.clv);
  end loop;
end;
/

//implementing cursor for loop to display top 20 customers with highest average transactions
begin
 for r in (
  select customer_id, average_transaction
  from rfm_table
  order by average_transaction desc
  fetch first 20 rows only
  )
  loop
   dbms_output.put_line( 'customer id: ' || r.customer_id ||'   average_transaction: ' || r.average_transaction);
  end loop;
end;
/