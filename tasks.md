# 16FEB2026:
1. Discussion with Raj about strategy and setup changes.
2. Discussion with Snehal about gui changes in active/inactive window for selection or no selection of bots to increase/decrease wind rate.
3. Discussion with team for gui related doubts, strategy and mono related doubts. Single order, bot timer, global pause and rejection handler.
4. Started testing single order in local simulation.

# 17FEB2026:
1. Discussion with Snehal about gui changes.
2. Helped Shubham with MSEI FIX Login.
3. Prepared pcap for testing Atharva's data store/player code.

# 18FEB2026:
1. Researched and discussed charges with Devendra sir, Krishna sir and Pravin.
2. Checked box wind rate file with new correct charges with Devendra sir and discussed issues.
3. Checked wind rate calculations in debug.

# 19FEB2026:
1. DIA BFO RMS cash in hand breach issue due to multiple rejection for lpp limits. Checked logs and tested in local simulation to check issue in RMS updates.
2. DIA BFO checked with Pravin and Devendra sir's issue with bidding logic due to mod gap and 2 second timeout. Updated binary for 1 second modifications.
3. Charged calcultions checked.

# 24FEB2026:
1. Finished solving all issues with eobi data store. Fixed lpp and default case. Verfied working for enitre pcap.
2. 

# 26FEB2026:
1. Added single order code of herambh's rb sir setup and fixed compilation issues and tested working in simulation.
2. Helped shubham with fix protocol issues checking errors and verified fix42.xml file.


# 15APR2026:
1) Make a startgy calling fuctuin for rejaction handle.
2) Correct the error code for rejaction handling.
3) Make single bot_place_order and identify sqoff order and do smart_routing.
4) throttal gloabal pause on and off from user.
5) first order cancel on call of timer.
6) bot modify order wihth smart logic to manage throttal, buy no up and sell no down price after x% reached.

---

# 16APR2026: 
## BOX TODO:
## Rejection Handling
## BUG: Maker modify rejected — maker_quote_price_last desync
- Use orders_placed confirmed price to retrive last confirmed price if modify order gets rejected.
## MISSING: Maker cancel rejected — no explicit recovery log or reason preservation
- Do nothing. Everything is logged.

## Price-on-Book Check Before Maker Placement: Review Summary
### BUG 1: Only one side of book checked at taker depth before placement
- One side order book checked. Should we check both ? Tested on one side order book.
### BUG 2: Qty at execution depth not checked against order size
- Worse prices.
- In live partial trades can happen even with qty match then what ? Worse prices in this case too ?

## Multi-ETI Routing and OPS Throttle
- What is at ETI line_no:1541? : Optimisation for continuous maker partial trades.
- Does bot_modify_order_bfo route to the ETI the order was originally placed on? : Yes

## ETI Throttle Signal / Global Bidding Pause
### MISSING 1: Throttle error code not identified
- Need to implement throttle error code condition in rejection handle.
- Other error codes also.
### MISSING 2: Global throttle flag does not exist
### MISSING 3: Throttle set path in `handle_rejection_bfo`
### MISSING 4: Throttle check in wind phase
### MISSING 5: Operator resume — GUI control via TCP port 8181

## Bot Timer / Stale Data: Maker Cancel with Contract Identification
### BUG 1: `taker_prices_valid` — no per-contract identification in log
### BUG 2: `DATA_STALE` block — no per-contract identification in log
### BUG 3: Zero timestamp not distinguished from stale

## Self Trade: Review Summary
### BUG: Self-trade retry counter in `order_t` — chain is unbounded

---

# 17APR2026:
## MTS BFO Setup Installation
## Box Strategy rejection handler changes, bot place/modify/cancel function changes and discussion with Raj and Krishna sir.

---

# 21APR2026:
# Single Order Bot changes. 
- Tested working for Raj changes. [x]
- Single order price zero allow or not ? If allowed what checks should be present. [x]
- Update code from herambs tbt_nfo_single_order add dpr and validation_price checks for modify. [x]
- Check all todo.
- Use best_percent for modify to become best or opposite. [x]

---

# 22APR2026:
## MTS:
- Pre-open data in bot issue started wind phase timer which started bot action instead of waiting for 20 seconds initial sleepage time.
## BOX: Single order testing:
- Tested new code for single order with price/zero and for multiple rounds. 
- Fixed partial trade qty value issue in eti test file.
- Tested working for partial trade. 
- Checked all FIXME code.
---
# 23APR2026:
## MTS:
- Packet drop issue. Reduced correct_mbp printing in eobi. Fixed 9:15 check separated 9:16 check for snapshot recovery. Fixed fcast fetch token, no details bug.
- Updated ops to 980 from 850.
## BOX Testing:
- Tested with data player to chekc working of new box strategy code. Checked order book price/qty depth validations.
- Discussed testing of box in live server with c2c setup and changes required to run both setups simultaneously.
---
# 24APR2026:
## MTS:
- Checked eobi 9:15 time check issue. Made changes to fix time to 9:14. Tested working of binary.
## BOX Testing:
- Discussed pending work with Raj and running simulation on live server with changes in database.
---
# 27APR2026:
## BOX:
- Discussed with team regarding using of c2c server together with bfo box setup. 
- Discussed db, logs, db ltcp path changes and issues.
- Prepared box setup on .25 server. Compiled and checked issues while running.
- Discussed with team reagarding Box gui:
1. Long, short type display in box execution report.
2. Show all opp box running for particular box.
3. Traded opp box needs to be checked if multiple opp box running. Show in multiple lines opp boxes.
4. What if strategy sq off 1st leg itself? Then will it display properly and what about its opposite box will it show more quantity if it gets trade ?
5. Only single order otr window.
6. Development of box report using bootstrap js.

---
# 28APR2026:
## BOX on C2C server:
### Database and other changes done to run Box setup
1. Updated BFO termctcl value in DEALER_MASTER.
2. Updated dealer and client rms table columns for BFO and updated BFO RMS values.
3. Added tables: BOX_BFO GENERIC_4L_STRATEGY BOX_EXECUTION_REPORT (no-data)
4. Addedd BSE_ETI_MAPPING.csv file in /home/krd.
5. Updated BFO_SEC_MAP table.
6. Added /home/krd/.gdbinit file to improve productivity. (automatic b exit and avoid debuginfo download question)
7. Inserted into STRATEGY_MASTER table for BFO SINGLE_ORDER and 3L strategies.
8. Added column SUB_CLIENT_ID in BOT_PARAM.
9. Tested single order bot.

---
# 29APR2026:
## Atharva review.
## BOX:
### Discussion:
1. BER table use or not ? Use 4L table + bot trade ?
2. Bot no issue between c2c and box setup.
3. Separate DATABASE for bfo setup.
4. Use scanner for csv generator.
5. CSV generator strk1 always less than strk2.
### Work:
- Checked single order query for changes.
- Checking of database name related issues.
- Made changes for db name in bot interface, fcast, eobi, tick-nfo-main.
---
# 30APR2026:
## Box:
- Tested box setup changes for separate logs and database connection.
- Tested Single order bot.
---
# 12MAY2026:
## Box:
- New bfo upload.
- Tested strategy.
- Checked eobi ltp issue on restart. (Take ltp from nfcast ?)
- Checked round complete values and fixed buy/sell print logs.
- Discussed margin qty calculations with Rupesh.
- Tested margin freeup/allowed/disallowed for long/short bots.
---

# 18MAY2026:
## Box:
- TODO:
1. Order book print PE <-> CE.
2. Maker and Taker identity print.
## CRS NOTIS:
- Notis new setup on new machine. (30 mins)
---
# 19MAY2026:
## Box:
- Made changes to print box details about maker and takers.
- Discussed margin issue due to previous positions with Rupesh.
- Checked issue with maker leg bot param values.
- Fixed dpr zero check.
---
# 20MAY2026:
## Box:
- Maker not fired due to stale data
- Fire one reversal
- Reversal closeout step B
- Reversal closeout step C
- Reversal Emergency stop DPR timeout
- Cancel Maker if trade conf not received
- Takers closeout step B
- Takers closeout step C
- Takers Emergency stop DPR timeout
- Takers Trade on closeout step C
- Takers t2 t3 trade + t4 Cancel (bot stop DPR timeout)
- Buy/Sell maker quote price below/above 5th depth
- T2 anad T4 Order modified same price on closeout step B
---
# 21MAY2026:
## Box:
- Reversal complete flag issue.
- Multiple bot seg fault issue.

---
# 29JUN2026:
## Box:
- BFO Box llm strategy testing  for takers throttle rejection and bot stop issue. 
- Fixed eti test function calls to test for rejections properly.
- Checked bot lock issue on takers rejections. Unable to find exact reason. Checked logs and code to find whats taking lock.
## MTS:
- Checked MTS BFO loss trades issue. Mahesh sir increase max allowed price limit 1000 which lead to modifications over 700 Rs for bidding legs and larger got late trades in 2,3,4 leg orders due to price issue. 
- Made changes to pause bot for 5 seconds which such increase in price is goind to happen instead of stopping bot as requested by sir.
## NFO Datastore:
- Discussed NFO fcast data changes for new transcodes with Atharva for NFO data store component. 
- Explained required changes and explained working of MC_L/ MC_LL macros which needs to be used in code to make adjustments.

---
# 01JUL2026:
## Antique Extranet:
- Checked working for SLB market. Taking too much time to finish.
## MTS BFO:
- Checked logs to verify working of changes for bot pause.
## Box:
- Tested throttle rejection on takers found issue in handle_takers_live and advance_closeout_leg which does not re-order takers or reversal.
- Research for cases using claude.
- Updated strategy with new handle_takers_live code which will place new orders for rejected takers or fire reversal when no takers are filled.

---
# 02JUL2026:
## Antique Extranet:
- Checked working for SLB and FO market. Taking too much time to finish. Con call with NSE for the issue.
## Box:
- Fixed llm code for retry reversal and takers rejected orders. 
- Tested self trade reject again and fixed interference of throttle/direct rejection block for order id == 0.
- Checked llm code to verify steps/ladder for takers and bot stop when retry is exhausted.

---
# 15JUL2026:
## Box:
- Discussed with Rupesh about all gui tasks list.
- SQ OFF all button testing.
- Prepared setup on 116, checked working of binaries and fixed mono compile issues.

---
# 16JUL2026:
## Box:
- Tested working of redis multicast and new f7 m2m report.
- Discussed with Rupesh.

---
# 17JUL2026:
- Prepared all binaries with proper native and uploaded on lares server.
- Tested working of BOD process start/stop files.
- Fixed database name issue in BOD scripts for CHANAKYA_BFO database.
- Checked working of monolith setup.
- Added routes and configure net card. Checked cpu usage.

---
# 20JUL2026:
## LARES BOX:
- Fixed eti test and live compilation issue. Made changes in function call and Makefile.
- Checked eobi data in bots. Verified data of illiquid scrips. Checked issue with eobi snapshot server.
- Fixed start/stop scripts for BOD/EOD process.
- Tested for login and provided error log to sonalika maam.

---
# 21JUL2026:
## LARES BOX:
- Checked login issue and fixed backup script. 
- Added printing in snapshot component to debug data.

---
# 22JUL2026:
## LARES BOX:
- Worked to fix mono and eobi snapshot component disconnect issue.
- Solved seg fault in snap shot component.
- Checked all components were ready and waiting for algoid/client details from lares.
- Checked all pages are running for demo to trader.

---
# 23JUL2026:
## LARES BOX:
- redis start stop command and login checked.
## C2C CAS broadcast changes:
- C2C CAS broadcast changes inc c2c ncm/bcm in lares-db-bse-colo and lares-db-bse-colo-2.

---
# 24JUL2026:
## C2C CAS:
- lares-db-bse-colo
- elixir raj setups CAS
- meeting, discussion on box

---
# 27JUL2026:
## BOX:
- Packet drop testing with printing.
- Checked logs for packet drop counts.
- Delete unwanted logs to save disk space.
## Elixir CAS changes.

---
# 28JUL2026:
## BOX:
- Packet drop testing with and without print.
- Tested with print for 40 bots got no drop.
- 600 bots with 4 line print getting drops.
## Elixir CAS change 99 setup.
## CRS C2C-170 CAS changes.

---
# 29JUL2026:
## CRS C2C-170 CAS changes.
## DATASTORE:
- Checked Atharva's code for CAS changes in ncm, nfo and bcm datastore components.

---
# 20AUG2026:
## LARES BOX:
- Live demo to trader and started strategy bots.

-----
# 31AUG2026:
## Lares Box:
- Helped trader with gui issues and doubts. 
- Checked logs for slippages and latency issues. Discussed with Raj and Pravin.
- Discussed issues and requirements with Patel sir and Pravin with Trader.
- Made changes in box gui to display lot number.

---
# 01SEP2026:
## Lares Box:
- Checked slippage issues.
- Made changes in box gui to update lot size in database for box strategy.
- 
---
# 04SEP2026:
## Lares Box:
- CAS changes.
## MTS Box:
- CAS changes.
## BSE Datastore CAS changes.

---
# 05SEP2026:
## BSE BFO CAS mock and EOBI stream 15,16 changes. Lares, MTS and Datastore.

---
# 07SEP2026:
## Lares Box:
- Checked issue with loss on reversal trades.
- Made changes in profitability check to use net <= 0 instead of net < -(wind_rate).

---
# 08SEP2026:
## Lares Box:
- Fixed sq pending order invalid display issue.
- Checked loss in reversal trades.
- Checked latency issues.
- Discussed cost calc with Patel sir.
- Changed profitability check to 1 Rs to reduce loss on reversal.

---
# 30OCT2026:
## Chanakya Mom Development till now:
### 30OCT2026:
- Fixed chanakya mom compilation issues in makefile, object targets, flags, and code errors for both mono and single binary version for nse/bse fcast.
- Checked calloc/posix_memalign issue and researched for correct approach for creating this_db_map for memory efficiency. Discussed with Ketan and Raj.
- Fixed missing includes in files after fixing delete for old object files in makefile.
- Working to solve bse single binary issue after making changes for segment wise map, thread and making changes as per _INDIVIDUAL_MUL flag.

---
# 20NOV2026:
## Chanakya Mom Development till now:
- Finished thread and single process changes for Mom nse multicast setup.
- Started testing for single process for ncm and nfo data using pcap.
- Fixed decoding errors and lookup segfaults. Fixed code for all transcodes.
- Fixed decoding for NFO data after checking with document. Fixed pointer increments.
- Working to add pointer increment code in else conditions of invalid tokens for all transcodes.
- Working to fix single process binary makefile so that its not dependent on mono compilation object files.

---
# 23NOV2026:
## Chanakya MOM:
- Tested working of single multicast binaries for ncm and nfo.
- Fixed seg fault issues due to pointer increments.
- Tested working of monolith version for ncm and nfo data and fixed lookup issues.
- Fixed lookup seg fault issues and SIGKILL seg fault issues due to low memory.
- Fixed decoding issues due to presence of static variables inside interpret and read udp functions due to which values were getting overwritten.
- Tested in debug to verify values.
- Created Makefile for single multicast binary.

# 26NOV2026:
## Chanakya MOM:
- Tested nse multicast with flags enabled/disabled for ncm/nfo.
- Started making changes in bse multicast for using thread context.
- Made changes to add bcm/bfo global ctx and thread.
- Made changes in multicast file to add ctx allocations and initialize ctx values.

---
# 27NOV2026:
## Chanakya MOM:
- Started making changes for multithread for BSE NFCAST component.
- Added ctx and thread globals in new global file for bcm and bfo.
- Started making changes in bse multicast file to use ctx.
- Added ctx initialization and prepare db map changes.

---
# 30NOV2026:
## Chanakya MOM:
- Made changes to fix errors after removing globals and added use of ctx variables for server and ports.
- Changed IN_LEN to IN_LEN_BSE to solve already defined issue due to presence in NSE multicast header.o
## Searched for old mcx setup with rms value as per lot size trading unit.

---
# 01DEC2026:
## Chanakya MOM:
- Worked to fix issues in compilation for fcast context header and includes in tbt files.
- Searched for all include levels and reason for undefined errors in tbt code.
- Made changes to move get scrip lookup code in nse and bse multicast reader code to fcast context header file.
- Made changes in code to use proper includes.

---
# 02DEC2026:
## Chanakya MOM:
- Worked to fix issues in compilation for fcast context header and includes in tbt files.
- Searched for all include levels and reason for undefined errors in tbt code.
- Made changes to move get scrip lookup code in nse and bse multicast reader code to fcast context header file.
- Made changes in code to use proper includes.

---
# 04DEC2026:
## MTS BFO 3L and BOX OTM changes:
- Added new flag for SECOND_LEG_OTM_PRICE_IS_ZERO
- Added checks for invalid price bot stop.
- Added flag updates in current wind rate calculations while setting second order price.
- Made changes in both 3L Generic and Box strategies wind phase and trade handler.
- Confimed changes with Pravin.

---
# 05DEC2026:
## MTS BFO Mock IOC order testing

---
# 07DEC2026:
## MTS BFO OTM-Zero Changes Testing:
- Tested for bidding orders in combinations of zero price OTM option second leg with Mahesh sir for BOX and 3L strategies.
## Chanakya MOM BSE NFCAST Changes:
-

---
# 14DEC2026:
## Chanakya MOM code reading:
- Started reading from cmd start in bot managment in bot-interface.c
- Checked cmd parsing functions and macros for key/value parsing.
- Checked Krishna sir's query regarding changing calloc of order bucket to static array.
- Checked code to find new implementation of orders_placed array -> found market state struct bot_market_state_t which has order_t *orders and bot_param has bot_market_state_t *ncm/*nfo/etc...
-

---
# 15DEC2026:
## Chanakya MOM new changes:
- NCM/NFO market rms value is in rupees or paise ??? for other market its in paise ( _s * 100)
- ctx->download_q_length = 5000000; //SG:FIXME: rewrite already set above nse-confirmation.c : 396
- seg->max_securities    = MAX_NCM_SECURITIES; //SG:FIXME: from fcast ??? bot-interface-ncm.c : 60
- bot_interface_t *gl_ncm_fcast_bot_list[MAX_NCM_SECURITIES][MAX_BOT_PER_SCRIP] = {{NULL}};
  Type: `bot_interface_t *[50000][25] (aka struct bot_interface_s *[50000][25])` 
  Value = `{{0}}` 
  should we calloc this ? Krishna sir said to check this_db_map of tbt.
- Claude : - Bots are called in slot order, on the TBT reader thread, so a slow bot delays the next packet. (This can cause problem for NFO order book updates)

---
# 16DEC2026:
## Chanakya MOM:
- Checked tbt and bot lock mechanism. Lock check is in bot.
- Asked claude to explain in which case tbt will wait for on_tbt_tick to finish and will it cause delay in processing new packets.
- Checked how this_db_map_t of tbt is implemented and how list is created for bots and used for tbt data.
- Checked tbt code to see if lock exists then asked claude to explain about tbt handler for loop for on_tbt_tick that until its finished feed-parser wont process new data.
- Read explanation from claude about bot_place_order function for placing orders to exchange explain the check and RMS checks.
- Created TODO list to keep track of project specific tasks.

---
# 17DEV2026:
## Chanakya MOM:
- Checked new code sent by Krishna sir.
- Checked rms code and bot place order code part to understand working.
- Read more about usage of bot_segment_t segment_master_t bot_interface_t how they are linked and how are they used from system boot to bot (Surya) start and later order placing.
- Discussed with Krishna sir regarding rms security wise limit changes.
- Discussed with claude regarding usage in bot paths for segment master and bot segment.

---
# 18DEC2026:
## Chanakya MOM:
- Going through system boot code again to understand the flow.
- Checked rms loading part where we load it directly if "boot" or after "download".
- Checked working of setting flags and loading of rms and asked explanation from claude.
- Checked flow of rms from loading to setting for a bot and use it.
- Read about c builtin atomics __atomic_load_n and store used to get lock and update values.
- 

---
# 24DEC2026:
- Checked bash scripts generated by claude to verify testing activity and steps.
- Asked claude to create different scripts to divide testing part into steps in files.
- Checked test results and things tested.
- Checked findings from NCM simulation test which require decisions from us as claude ask for them.
- Checked bot logs and enabled debug and rms debug to verify working with prices and limits.

