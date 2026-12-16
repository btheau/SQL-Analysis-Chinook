/* Sample Chinook tables, so the queries below run without the original database */
libname c ".";

data c.customers;
  length country $10 company $12;
  input customerid country $ company $ supportrepid;
  datalines;
1 Canada NA 3
2 Canada Acme 3
3 USA NA 4
4 USA NA 4
5 Brazil Embraer 5
6 France NA 3
7 France NA 5
8 India NA 4
9 Germany NA 3
10 Chile NA 5
;
run;

data c.invoices;
  input invoiceid customerid invoicedate :datetime20. total;
  format invoicedate datetime20.;
  datalines;
1 1 15JAN2009:10:00:00 3.96
2 2 20FEB2009:11:00:00 5.94
3 3 05MAR2009:12:00:00 1.98
4 4 11MAR2010:09:30:00 8.91
5 5 25MAR2010:14:00:00 13.86
6 6 02JAN2011:08:00:00 0.99
7 7 17JUN2011:16:00:00 7.92
8 8 30JUN2011:17:00:00 3.96
9 9 12JAN2012:18:00:00 5.94
10 10 28FEB2012:19:00:00 1.98
11 1 09MAR2012:10:00:00 6.93
12 3 21JAN2013:13:00:00 2.97
;
run;

data c.invoice_items;
  input invoicelineid invoiceid trackid unitprice quantity;
  datalines;
1 1 1 0.99 2
2 1 2 0.99 2
3 2 3 0.99 3
4 2 4 0.99 3
5 3 1 0.99 2
6 4 5 0.99 4
7 4 6 0.99 5
8 5 7 0.99 7
9 5 8 0.99 7
10 6 2 0.99 1
11 7 9 0.99 4
12 7 3 0.99 4
13 8 10 0.99 2
14 8 11 0.99 2
15 9 1 0.99 3
16 9 12 0.99 3
17 10 4 0.99 2
18 11 5 0.99 4
19 11 13 0.99 3
20 12 6 0.99 3
;
run;

data c.genres;
  length name $12;
  input genreid name $;
  datalines;
1 Rock
2 Jazz
3 Metal
4 Latin
;
run;

data c.media_types;
  length name $24;
  input mediatypeid name &$24.;
  datalines;
1 MPEG audio file
2 Protected AAC file
;
run;

data c.tracks;
  input trackid genreid mediatypeid bytes;
  datalines;
1 1 1 5510424
2 1 1 3990994
3 2 1 4331779
4 3 2 6290521
5 4 1 6713451
6 1 2 7636561
7 2 1 6852860
8 3 1 6599424
9 4 2 8611245
10 1 1 6566314
11 2 1 4750255
12 3 2 3771122
13 1 1 5000001
14 4 1 4100000
15 2 2 2000000
;
run;

data c.employees;
  length lastname $10 title $20;
  input employeeid lastname $ title :$20. birthdate :datetime20. hiredate :datetime20.;
  format birthdate hiredate datetime20.;
  datalines;
3 Peacock Sales_Support_Agent 29AUG1962:00:00:00 01MAY2002:00:00:00
4 Park Sales_Support_Agent 19MAR1958:00:00:00 02MAY2003:00:00:00
5 Johnson Sales_Support_Agent 29MAR1973:00:00:00 04OCT2003:00:00:00
6 Mitchell IT_Manager 01JUL1973:00:00:00 17OCT2003:00:00:00
;
run;

/***16**/
PROC SQL; 
title 'Sales per Genres (16)';
SELECT DISTINCT g.name, count(ii.invoiceLineid) as Purchases, 
SUM(ii.UnitPrice*ii.Quantity) as Sales format=dollar8.2,
CASE WHEN count(ii.invoiceLineid) > 200 then "High"
		when count(ii.invoiceLineid) > 60 then "Medium"
		else "Low" end as level
FROM c.genres g, c.tracks t, c.invoice_items ii
WHERE g.genreid = t.genreid
AND t.trackid = ii.trackid
GROUP BY 1
ORDER BY 2 DESC;
QUIT;

/***17***/
PROC SQL; 
title 'Genres summary (17)';
SELECT DISTINCT level, count(name) as Number_of_Genres, SUM(Sales) as Total_Sales format=dollar8.2, 
ROUND(SUM(Sales)/2328.6,0.1)*100 as Percentage
FROM (SELECT DISTINCT g.name, count(ii.invoiceLineid) as NumberofPurchases, 
SUM(ii.UnitPrice*ii.Quantity) as Sales, CASE WHEN count(ii.invoiceLineid) > 200 then "High"
		when count(ii.invoiceLineid) > 60 then "Medium"
		else "Low" end as level
FROM c.genres g, c.tracks t, c.invoice_items ii
WHERE g.genreid = t.genreid
AND t.trackid = ii.trackid
GROUP BY 1)
GROUP BY 1
ORDER BY CASE WHEN level = "High" THEN "1"
			  WHEN level = "Medium" THEN "2"
			  ELSE level END ASC;
QUIT;

/***18***/
PROC SQL;
title 'Tracks purchased (18)';
SELECT  Purchases, count(trackid) as Number
FROM (SELECT trackid, CASE WHEN count(trackid) = 2 THEN "2 times"
						 	 else "1 times" End as Purchases
		FROM c.invoice_items
		GROUP BY trackid)
GROUP BY 1;
QUIT;

/***19***/
PROC SQL; 
title 'Media types sales (19)';
SELECT DISTINCT m.name, COUNT(t.trackid) as Number_of_purchases, 
SUM(ii.unitprice*ii.quantity) as Sales format=dollar8.2,
CASE WHEN count(t.trackid) > 200 then "High"
WHEN count(t.trackid) > 60 then "Medium"
ELSE "Low" end as Level
FROM c.media_types m, c.tracks t, c.invoice_items ii
WHERE m.mediatypeid=t.mediatypeid
AND t.trackid = ii.trackid
GROUP BY 1
ORDER BY CASE WHEN level = "High" THEN "1"
			  WHEN level = "Medium" THEN "2"
			  ELSE level END ASC;
QUIT;


/**** QUESTION 2*****/
