MadMax Gaming is a short program that holds data for a gaming store.  It holds customer information, their orders, and the games/products.

The customer table has a customerID, customer first name, and customer last name.  The orders table hold order ID, game UPC, order quantity, and total cost.  
There is also a video games table with all of the details about the games.

There is a shopping cart, how to exit, about section, add to cart, and home buttons.

In the shopping cart form you have continue shopping, clear cart, remove item, and check out.

## Run it locally

This is a Texas State Technical College (TSTC) class final project. The local database setup was added in December 2026 with help from Grok.

- Visual Studio with the .NET desktop workload
- SQL Server LocalDB
- SAP Crystal Reports for Visual Studio (64-bit, SP40 or newer), for the checkout receipt

Run `setup_madmax_local.sql` in a New Query connected to `(localdb)\MSSQLLocalDB` (SQL Server Object Explorer or SSMS). Set the project Platform target to x64. Copy the `0001.jpeg`–`0010.jpg` images into a Pics folder next to the built exe.

The checkout's Crystal report still points at the old server. Before the receipt works, open the report and use Database > Set Datasource Location to point it at LocalDB (ODBC Driver 17 for SQL Server).
