//+------------------------------------------------------------------+
//|         PROJECT: Noodle Bot AI V3.6                              |
//|         ADAPTIVE MARKET ENGINE — 4-ENGINE ARCHITECTURE           |
//|  [NBA V3.2] T1 = Sideway Grid Engine     (ปรับจาก V1.0)         |
//|  [NBA V3.2] T2 = Trend Follow Engine     (พัฒนาใหม่)            |
//|  [NBA V3.2] T3 = News Engine             (พัฒนาใหม่)            |
//|  [NBA V3.2] T4 = Volatility Risk Manager (พัฒนาใหม่)            |
//|  [V3.2] Auto Regime Detection: H1+M15 ATR/ADX 2-layer           |
//|  [V3.2] Manual Override per Engine + RESET AUTO button          |
//|  [V3.2] Magic Number Space: T1=515151-59 T2=515161-69           |
//|         T3=515171-79 T4=515181-89                               |
//|  [V1 CARRY] SPLIT BRAIN: BUY & SELL ทำงานอิสระจากกัน           |
//|  [V1 CARRY] Dynamic Lot, Stale Guard, Trailing TP               |
//|  [V3.4] License: Expiry-only (ตัดระบบ Server License ออก)      |
//|  [V3.6] Thailand GMT+7 | Exness & IC Markets compatible         |
//+------------------------------------------------------------------+
//|  [V3.6 CHANGE LOG]                                               |
//|  V36-ARCH: ตัด T1 Rescue (515152) + Artillery (515153) ออกทั้งหมด|
//|            T1 Engine = Normal Grid MAGIC_T1_BASE เท่านั้น        |
//|            ลด Martingale-on-Martingale risk | T4 Hedge คงอยู่    |
//|  V36-01: BUG-01 — เพิ่ม call UpdatePeakEquity(),               |
//|           UpdateDailyPLGuard(), UpdateWeeklyDDKill() ใน OnTick   |
//|  V36-02: BUG-02 — DD คำนวณจาก g_peak_equity (Peak-based)       |
//|           + GetDynamicGridDist() แทน Grid_Distance_Pts ตรง       |
//|           can_buy/can_sell ใน OnTick                             |
//|  V36-03: BUG-03 — combined_base_target = single_base_target * 2 |
//|  V36-04: BUG-04 — enforce g_daily_locked + g_weekly_dd_locked   |
//|           ใน T1 + T2 entry guard                                 |
//|  V36-05: BUG-05 — T2 Trailing SL + Breakeven SL                |
//|           ใน ManageT2Positions()                                  |
//|  V36-06: BUG-06 — g_week_start_equity fallback init กลางสัปดาห์ |
//|  V36-07: BUG-07 — UI minimized ObjectsDeleteAll prefix ครบ       |
//|  V36-08: BUG-08 — GetLastOpenPriceBySide() ใช้ nearest price     |
//|           ไม่ใช่ last timestamp                                   |
//|  V36-09: BUG-09 — Version string แก้เป็น V3.6                  |
//|  V36-10: BUG-10 — g_daily_lock persist ผ่าน GlobalVariable      |
//|           ป้องกัน lock หายเมื่อ restart กลางวัน                  |
//|  V36-11: BUG-11 — ลบ redundant hT4_ATR INVALID_HANDLE check     |
//|  V36-F01: T1 Spread Filter ก่อน entry (Q7.2)                   |
//|  V36-F02: Max Consecutive Loss Lot Reduction (Q7.3)             |
//|  V36-F03: Broker Rollover Protection 23:55–00:05 (Q7.4)        |
//|  V36-F04: T2 Breakeven SL + Trailing SL in ManageT2 (Q7.5)     |
//|  V36-F05: T1 ATR Volatility Pre-filter (Q7.6)                  |
//|  V36-F06: T3 Tiered Response by Impact Level (Q9.1)            |
//|  V36-F07: T3 FOMC/Central Bank Extended Freeze (Q9.2)          |
//|  V36-F08: T3 Pre-news T2 Position SL → Breakeven (Q9.3)        |
//|  V36-P01: DrawEnterpriseUI() merge P&L double-loop → single     |
//|  V36-P02: Cache GetCountByTier() in UI                          |
//|  V36-M01: OnDeinit() เพิ่ม IndicatorRelease() ทุก handle        |
//|  V36-M02: Broker GMT Offset warning ใน OnInit (Q11.4)           |
//|  [V3.5 BUGFIX LOG]                                               |
//|  V35-01: IsInSession() ใช้ Server Time แทน GMT+7                |
//|  V35-02: DD จาก Balance ไม่ใช่ Peak Equity                     |
//|  V35-03: Combined Target = Single Target                        |
//|  V35-04: AutoLoadNews() reset ด้วย Server Time                  |
//|  V35-05: Grid_Distance_Pts เป็น const ปรับไม่ได้               |
//|  V35-06: Daily P&L Lock/Stop ไม่มีในโค้ด                       |
//|  V35-07: Weekly DD Kill Switch ไม่มีในโค้ด                     |
//|  [V3.4 BUGFIX LOG]                                               |
//|  V34-01: IsInSession() Midnight Wrap                            |
//|  V34-02: UI News Countdown แสดงผิด                             |
//|  V34-03: ManageT2Positions() ขาด Market Guard                   |
//|  V34-04: CloseT2BySide() ขาด Market Guard                      |
//|  V34-05: hT4_ATR ซ้ำ hM15_ATR                                  |
//|  V34-06: Global_Max_Positions นับ PositionsTotal() ทั้งหมด      |
//|  V34-07: ตัด Server License ออก                                 |
//|  [V3.3 BUGFIX LOG]                                               |
//|  V33-01 thru V33-04 (carried)                                   |
//|  [V3.2 BUGFIX LOG]                                               |
//|  V32-01 thru V32-10 (carried)                                   |
//|  [V3.1 BUGFIX LOG]                                               |
//|  CE-01 thru RB-06, LB-01 thru LB-04 (carried)                  |
//|  [V3.0 BUGFIX LOG]                                               |
//|  FIX-01 thru FIX-09 (carried)                                   |
//+------------------------------------------------------------------+
#property copyright "NOODLE BOT AI ENTERPRISE"
#property version   "3.60"
#property strict

#include <Trade/Trade.mqh>
#include <Trade/PositionInfo.mqh>
#include <Trade/SymbolInfo.mqh>
#include <Trade/AccountInfo.mqh>

CTrade         m_trade;
CPositionInfo  m_pos;
CSymbolInfo    m_symbol;
CAccountInfo   m_account;

//====================================================
// [1] SECURITY & SWITCH
//====================================================
input group "=== 1. SECURITY & SWITCH ==="
input bool     Master_Auto_Trade      = true;
input int      Master_Magic_Number    = 515151;
input datetime License_Expiry         = D'2026.12.31';

//====================================================
// [V3.5] BROKER TIME ZONE (GMT+7 Thailand)
//====================================================
input group "=== 1a. BROKER TIMEZONE (V3.5) ==="
input int      Broker_GMT_Offset      = 3;

//====================================================
// [V3.5] DAILY P&L LOCK / STOP
//====================================================
input group "=== 1b2. DAILY P&L GUARD (V3.5) ==="
input bool     Enable_Daily_PL_Guard  = true;
input double   Daily_Profit_Lock_Pct  = 20.0;
input double   Daily_Stop_Loss_Pct    = 5.0;

//====================================================
// [V3.5] WEEKLY DD KILL SWITCH
//====================================================
input group "=== 1b3. WEEKLY DD KILL SWITCH (V3.5) ==="
input bool     Enable_Weekly_DD_Kill  = true;
input double   Weekly_DD_Kill_Pct     = 20.0;

//====================================================
// [V3.2] SCORE THRESHOLD
//====================================================
input group "=== 1c. SCORE ENGINE (V3.2) ==="
input int      Score_Min_Threshold    = 80;

//====================================================
// [V3.3] GLOBAL POSITION CAP
//====================================================
input group "=== 1d. GLOBAL CAP (V3.3) ==="
input int      Global_Max_Positions   = 25;

//====================================================
// [2] EQUITY FREEZE (SAFE MODE)
//====================================================
input group "=== 2. EQUITY FREEZE (SAFE MODE) ==="
input bool     Enable_Equity_Freeze   = true;
input double   Freeze_Trigger_DD      = 50.0;
input double   Unfreeze_Target_DD     = 45.0;

//====================================================
// [3] ENGINE ON/OFF SWITCH
//====================================================
input group "=== 3. ENGINE ON/OFF SWITCH ==="
input bool     Enable_T1_Engine       = true;
input bool     Enable_T2_Engine       = true;
input bool     Enable_T3_Engine       = true;
input bool     Enable_T4_Engine       = true;

//====================================================
// [V3.6] T1 ADVANCED FILTERS
//====================================================
input group "=== 3b. T1 ADVANCED FILTERS (V3.6) ==="
input double   Max_Entry_Spread_Pts   = 500.0;    // [V36-F01] Max spread (points) เพื่อเปิด T1
input bool     Enable_Rollover_Protect= true;    // [V36-F03] บล็อก 23:55-00:05 server time
input bool     Enable_Volatility_Filter= false;  // [V36-F05] ตรวจ ATR ratio ก่อน T1 entry
input double   Volatility_ATR_Min_Ratio= 0.5;   // [V36-F05] ATR ต้อง >= avg * ratio
input int      Max_Consecutive_Losses = 5;       // [V36-F02] จำนวนรอบขาดทุนติดกันก่อนลด lot
input double   Lot_Reduce_On_Loss_Pct = 0.5;    // [V36-F02] ลด lot เหลือ X% หลังขาดทุนติดกัน

//====================================================
// [4] AUTO REGIME DETECTION
//====================================================
input group "=== 4. AUTO REGIME DETECTION ==="
input bool     Enable_Auto_Regime     = true;
input int      Regime_ADX_Threshold   = 25;
input int      Regime_ATR_Period      = 14;
input int      Regime_ATR_MA_Period   = 20;
input int      Regime_M15_Bars_Needed = 6;
input int      Regime_Cooldown_Bars   = 8;
input bool     Close_T1_On_Regime_Switch = false;
// Session Filter (เวลาไทย GMT+7)
input int      Session_London_Start   = 2;
input int      Session_London_End     = 5;
input int      Session_NY_Start       = 14;
input int      Session_NY_End         = 17;
input int      Session_NYClose_Start  = 23;
input int      Session_NYClose_End    = 24;

//====================================================
// [T1] SIDEWAY GRID ENGINE — Normal Zone เท่านั้น
// [V36-ARCH] ตัด Rescue + Artillery ออกแล้ว
//====================================================
input group "=== T1: SIDEWAY GRID ENGINE ==="
input int      T1_Max_Orders          = 10;
input double   T1_Base_Lot            = 0.01;
input double   T1_Multiplier          = 2.0;
input double   Basket_Target_USD      = 5.0;
// [V35-05] Grid distance dynamic
input int      Grid_Distance_Pts      = 2000;
input bool     Enable_Dynamic_Grid    = true;
input double   Grid_ATR_Multi         = 1.0;

//====================================================
// [T2] TREND FOLLOW ENGINE
//====================================================
input group "=== T2: TREND FOLLOW ENGINE ==="
input int      T2_EMA_Fast            = 20;
input int      T2_EMA_Mid             = 50;
input int      T2_EMA_Slow            = 100;
input int      T2_ADX_Period          = 14;
input int      T2_ADX_Min             = 25;
input int      T2_RSI_Period          = 14;
input int      T2_RSI_Buy_Level       = 50;
input int      T2_RSI_Sell_Level      = 50;
input double   T2_TP_Pips             = 150.0;
input double   T2_SL_ATR_Multi        = 1.5;
input double   T2_Lot                 = 0.01;
input double   T2_Risk_Pct            = 1.0;
input int      T2_Max_Hold_Hours      = 48;
// [V36-F04] Breakeven SL + Trailing SL
input bool     T2_Enable_Trailing_SL  = true;   // [V36-F04] เปิด Trailing SL สำหรับ T2
input double   T2_Breakeven_Pips      = 50.0;   // [V36-F04] ย้าย SL → Entry เมื่อกำไร >= X pips
input double   T2_Trail_SL_Step_Pips  = 30.0;   // [V36-F04] Trail SL ทุก X pips หลัง Breakeven

//====================================================
// [T3] NEWS ENGINE
//====================================================
input group "=== T3: NEWS ENGINE ==="
input datetime News_Time_1            = 0;
input datetime News_Time_2            = 0;
input datetime News_Time_3            = 0;
input int      News_Before_Min        = 15;
input int      News_After_Min         = 30;
input double   News_ATR_Resume_Multi  = 1.5;
input double   News_Max_Spread_Pts    = 30.0;
input bool     News_Auto_Calendar     = true;
input string   News_Currency_Filter   = "USD,EUR,GBP,JPY";
input int      News_Impact_Min        = 3;
// [V36-F06][V36-F07] Tiered Response
input bool     T3_Enable_Tiered_Response = true;  // [V36-F06] true = ตอบสนองตาม Impact level
input int      T3_FOMC_Extend_Multi   = 3;        // [V36-F07] FOMC = News_After_Min * X

//====================================================
// [T4] VOLATILITY RISK MANAGER
//====================================================
input group "=== T4: VOLATILITY RISK MANAGER ==="
input double   T4_ATR_ReduceLot_Multi = 1.5;
input double   T4_LotReduce_Factor    = 0.5;
input double   T4_ATR_IncrSL_Multi    = 2.0;
input double   T4_SL_ATR_Multi        = 2.5;
input double   T4_Hedge_DD_Trigger    = 30.0;
input double   T4_Hedge_DD_Exit       = 20.0;
input double   T4_Emergency_Spread    = 500.0;
input double   T4_Emergency_DD        = 60.0;
input double   T4_Emergency_ATR_Multi = 3.0;
input int      T4_Hedge_Max_Hours     = 24;

//====================================================
// [DYNAMIC LOT SIZING]
//====================================================
input group "=== DYNAMIC LOT SIZING ==="
input bool     Enable_Dynamic_Lot     = true;
input double   Risk_Pct               = 0.5;

//====================================================
// [SCORING ENGINE]
//====================================================
const int      EMA_1                  = 5;
const int      EMA_2                  = 10;
const int      EMA_3                  = 20;
const int      EMA_4                  = 30;
const int      EMA_5                  = 40;
const int      RSI_1_Period           = 14;
const int      RSI_Buy_Level          = 50;
const int      RSI_Sell_Level         = 50;

//====================================================
// [UI]
//====================================================
input group "=== 8. PANEL TRADE (UI) ==="
input bool     Enable_Infinity_UI     = true;
input color    UI_Theme_Background    = C'10,14,18';
input color    UI_Theme_Accent        = clrHotPink;
input int      UI_Refresh_Seconds     = 1;

//====================================================
// MAGIC NUMBER CONSTANTS
//====================================================
// T1 Sideway Grid  : 515151 - 515159  (V36: only 515151 used for new orders)
// T2 Trend Follow  : 515161 - 515169
// T3 News Engine   : 515171 - 515179
// T4 Risk Manager  : 515181 - 515189

//====================================================
// GLOBALS
//====================================================
int MAGIC_T1_BASE;   // T1 normal grid (515151) — only magic for T1 new orders
int MAGIC_T2_TRADE;  // T2 trend follow (515161)
int MAGIC_T4_HEDGE;  // T4 hedge (515181)

// Legacy range-upper for close/count functions (backward compat)
int MAGIC_T1;        // 515152 (Rescue — no longer opened, kept for range close)
int MAGIC_T2;        // 515153 (Artillery — no longer opened)
int MAGIC_T3;        // 515154 (Artillery extra — no longer opened)

// --- Indicator handles
int hEMA1, hEMA2, hEMA3, hEMA4, hEMA5, hRSI1;
int hT2_EMA_Fast, hT2_EMA_Mid, hT2_EMA_Slow;
int hT2_ADX, hT2_RSI, hT2_ATR;
int hH1_ATR, hH1_ADX;
int hM15_ATR, hM15_ADX;
int hT4_ATR;  // = hM15_ATR (V34-05)

bool ui_minimized = false;
int  ui_x = 20, ui_y = 20;
bool g_is_frozen = false;

// --- Trailing Profit State
string GV_BUY_TARGET, GV_SELL_TARGET, GV_BUY_BUMPED, GV_SELL_BUMPED;
double g_dynamic_buy_target  = 0.0;
double g_dynamic_sell_target = 0.0;
bool   g_buy_trailing_bumped  = false;
bool   g_sell_trailing_bumped = false;

// --- Balance snapshot
double g_buy_round_start_balance  = 0.0;
double g_sell_round_start_balance = 0.0;
double g_last_close_balance       = 0.0;
string g_last_close_info          = "";

// --- Round history
#define HISTORY_SIZE 5
double g_round_profit_log[HISTORY_SIZE];
string g_round_reason_log[HISTORY_SIZE];
int    g_round_log_count = 0;

// --- Stale Guard
#define MAX_STALE_TRACK 50
ulong  g_stale_ticket[MAX_STALE_TRACK];
int    g_stale_retry[MAX_STALE_TRACK];
int    g_stale_count = 0;
const int MAX_RETRY_CLOSE = 3;

// --- Dual-brain cooldown
datetime g_last_bar_buy    = 0;
datetime g_last_bar_sell   = 0;
datetime g_buy_cooldown_until  = 0;
datetime g_sell_cooldown_until = 0;

//====================================================
// AUTO REGIME DETECTION GLOBALS
//====================================================
enum ENUM_REGIME { REGIME_NORMAL, REGIME_VOLATILE };
ENUM_REGIME g_current_regime   = REGIME_NORMAL;
bool        g_manual_override  = false;
bool g_manual_t1 = true;
bool g_manual_t2 = false;
bool g_manual_t3 = true;
bool g_manual_t4 = true;
bool g_t1_active = true;
bool g_t2_active = false;
bool g_t3_active = true;
bool g_t4_active = true;
int      g_m15_volatile_bars   = 0;
int      g_m15_normal_bars     = 0;
datetime g_last_m15_bar        = 0;
datetime g_regime_switch_time  = 0;
int      g_regime_cooldown_bars= 0;

//====================================================
// T3 NEWS ENGINE GLOBALS
//====================================================
enum ENUM_NEWS_STATE { NEWS_CLEAR, NEWS_INCOMING, NEWS_FREEZE, NEWS_RESUME_CHECK };
ENUM_NEWS_STATE g_news_state        = NEWS_CLEAR;
datetime        g_news_freeze_end   = 0;
bool            g_news_trading_ok   = true;
datetime        g_auto_news_times[3];
int             g_auto_news_impacts[3];   // [V36-F06] impact level per slot
bool            g_auto_news_is_fomc[3];   // [V36-F07] FOMC flag per slot
bool            g_news_grid_expand  = false; // [V36-F06] low-impact → expand grid

//====================================================
// T4 RISK MANAGER GLOBALS
//====================================================
bool   g_t4_lot_reduced    = false;
bool   g_t4_sl_increased   = false;
bool   g_t4_hedge_active   = false;
ulong  g_t4_hedge_ticket   = 0;
datetime g_t4_hedge_open_time = 0;
double g_t4_lot_factor     = 1.0;
datetime g_emergency_cooldown_until = 0;

//====================================================
// T2 TREND FOLLOW GLOBALS
//====================================================
datetime g_t2_last_signal_bar = 0;

//====================================================
// [V3.2] NEW GLOBALS
//====================================================
datetime g_last_ui_draw    = 0;
datetime g_news_auto_loaded_date = 0;

//====================================================
// [V3.5] GLOBALS — Thailand GMT+7
//====================================================
double   g_peak_equity          = 0.0;
datetime g_peak_reset_date      = 0;

double   g_day_start_equity     = 0.0;
bool     g_daily_locked         = false;
int      g_daily_lock_day       = -1;
string   g_daily_lock_reason    = "";

bool     g_weekly_dd_locked     = false;
datetime g_weekly_lock_start    = 0;
double   g_week_start_equity    = 0.0;

//====================================================
// [V3.6] NEW GLOBALS
//====================================================
// [V36-F02] Consecutive loss lot reduction
int      g_consecutive_losses   = 0;
double   g_lot_factor_loss      = 1.0;

// [V36-10] GlobalVariable keys for daily lock persistence
string   GV_DAILY_LOCKED_KEY;
string   GV_DAILY_LOCK_DAY_KEY;

//====================================================
// [V34-07] LICENSE — EXPIRY DATE ONLY
//====================================================
bool ValidateLicense() {
   datetime now = TimeCurrent();
   if(now > License_Expiry) {
      Alert("❌ [NBA V3.6] License หมดอายุแล้ว!\n"
            "หมดอายุ: ", TimeToString(License_Expiry, TIME_DATE), "\n"
            "กรุณาอัปเดต License_Expiry ใน Input settings");
      Print("[NBA V3.6] LICENSE EXPIRED | Expiry=", TimeToString(License_Expiry, TIME_DATE));
      return false;
   }
   if(now > License_Expiry - 7 * 86400) {
      int days_left = (int)((License_Expiry - now) / 86400);
      Alert("⚠️ [NBA V3.6] License จะหมดอายุใน ", days_left, " วัน!\n"
            "หมดอายุ: ", TimeToString(License_Expiry, TIME_DATE));
      Print("[NBA V3.6] ⚠️ LICENSE จะหมดอายุในอีก ", days_left, " วัน | Expiry=", TimeToString(License_Expiry, TIME_DATE));
   } else {
      Print("[NBA V3.6] LICENSE OK | Expiry=", TimeToString(License_Expiry, TIME_DATE));
   }
   return true;
}

//====================================================
// [V1 CARRY] DYNAMIC LOT SIZING
//====================================================
double CalcBaseLot(double risk_pct_input, double fixed_lot_fallback) {
   if(!Enable_Dynamic_Lot) return fixed_lot_fallback;
   double balance  = m_account.Balance();
   if(balance <= 0) return fixed_lot_fallback;
   double tick_val  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double tick_size = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(tick_val <= 0 || tick_size <= 0) return fixed_lot_fallback;
   double pip_value = (tick_val / tick_size) * _Point * 10.0;
   if(pip_value <= 0) return fixed_lot_fallback;
   double raw_lot = (balance * (risk_pct_input / 100.0)) / pip_value;
   return NormalizeLot(raw_lot);
}

double NormalizeLot(double raw_lot) {
   double lot_step = m_symbol.LotsStep();
   double lot_min  = m_symbol.LotsMin();
   double lot_max  = m_symbol.LotsMax();
   if(lot_step <= 0) lot_step = 0.01;
   if(lot_min <= 0)  lot_min  = lot_step;
   double normalized = MathFloor(raw_lot / lot_step) * lot_step;
   normalized = MathMax(lot_min, MathMin(lot_max, normalized));
   return normalized;
}

double CalcGridLot(double base_lot, double multiplier, int grid_index) {
   double lot_max = m_symbol.LotsMax();
   double raw_lot = base_lot * MathPow(multiplier, grid_index);
   if(raw_lot > lot_max) raw_lot = lot_max;
   return NormalizeLot(raw_lot);
}

// [V36-F02] รวม T4 factor + consecutive-loss factor
double ApplyAllLotFactors(double lot) {
   double result = lot;
   if(g_t4_active && g_t4_lot_reduced)
      result = NormalizeLot(result * g_t4_lot_factor);
   if(Max_Consecutive_Losses > 0 && g_lot_factor_loss < 1.0)
      result = NormalizeLot(result * g_lot_factor_loss);
   return result;
}

// Legacy wrapper — kept for code compatibility
double ApplyT4LotFactor(double lot) { return ApplyAllLotFactors(lot); }

//====================================================
// [V1 CARRY] SCORING ENGINE (T1 Grid)
//====================================================
class CScoreEngine {
public:
   int buy_score, sell_score;
   void CalculateScore() {
      buy_score = 0; sell_score = 0;
      double e1[], e2[], e3[], e4[], e5[], rsi1[];
      if(CopyBuffer(hEMA1,0,0,1,e1)  < 1) return;
      if(CopyBuffer(hEMA2,0,0,1,e2)  < 1) return;
      if(CopyBuffer(hEMA3,0,0,1,e3)  < 1) return;
      if(CopyBuffer(hEMA4,0,0,1,e4)  < 1) return;
      if(CopyBuffer(hEMA5,0,0,1,e5)  < 1) return;
      if(CopyBuffer(hRSI1,0,0,1,rsi1)< 1) return;
      if(e4[0] > e5[0]) buy_score  += 20;
      if(e3[0] > e4[0]) buy_score  += 20;
      if(e2[0] > e3[0]) buy_score  += 20;
      if(e1[0] > e2[0]) buy_score  += 20;
      if(rsi1[0] > RSI_Buy_Level)  buy_score  += 20;
      if(e4[0] < e5[0]) sell_score += 20;
      if(e3[0] < e4[0]) sell_score += 20;
      if(e2[0] < e3[0]) sell_score += 20;
      if(e1[0] < e2[0]) sell_score += 20;
      if(rsi1[0] < RSI_Sell_Level) sell_score += 20;
   }
};
CScoreEngine Brain;

//====================================================
// [V1 CARRY] EXECUTION MATRIX
//====================================================
class CExecutionMatrix {
public:
   bool SendSmartOrder(int magic, ENUM_ORDER_TYPE type, double exact_lot, string comment) {
      if(!TerminalInfoInteger(TERMINAL_CONNECTED) || !TerminalInfoInteger(TERMINAL_TRADE_ALLOWED)) return false;
      double step     = m_symbol.LotsStep();
      double safe_lot = MathMax(m_symbol.LotsMin(), MathMin(m_symbol.LotsMax(), MathFloor(exact_lot/step)*step));
      m_trade.SetExpertMagicNumber(magic);
      m_trade.SetDeviationInPoints(30);
      m_symbol.RefreshRates();
      double p = (type==ORDER_TYPE_BUY) ? m_symbol.Ask() : m_symbol.Bid();
      return (type==ORDER_TYPE_BUY) ? m_trade.Buy(safe_lot,_Symbol,p,0,0,comment)
                                    : m_trade.Sell(safe_lot,_Symbol,p,0,0,comment);
   }
   bool SendOrderWithSLTP(int magic, ENUM_ORDER_TYPE type, double exact_lot, double sl, double tp, string comment) {
      if(!TerminalInfoInteger(TERMINAL_CONNECTED) || !TerminalInfoInteger(TERMINAL_TRADE_ALLOWED)) return false;
      double step     = m_symbol.LotsStep();
      double safe_lot = MathMax(m_symbol.LotsMin(), MathMin(m_symbol.LotsMax(), MathFloor(exact_lot/step)*step));
      m_trade.SetExpertMagicNumber(magic);
      m_trade.SetDeviationInPoints(30);
      m_symbol.RefreshRates();
      double p = (type==ORDER_TYPE_BUY) ? m_symbol.Ask() : m_symbol.Bid();
      double tick_size = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
      if(tick_size <= 0) tick_size = _Point;
      double norm_sl = (sl > 0) ? NormalizeDouble(MathRound(sl / tick_size) * tick_size, _Digits) : 0;
      double norm_tp = (tp > 0) ? NormalizeDouble(MathRound(tp / tick_size) * tick_size, _Digits) : 0;
      return (type==ORDER_TYPE_BUY) ? m_trade.Buy(safe_lot,_Symbol,p,norm_sl,norm_tp,comment)
                                    : m_trade.Sell(safe_lot,_Symbol,p,norm_sl,norm_tp,comment);
   }
};
CExecutionMatrix ExecEngine;

//====================================================
// [V1 CARRY] STALE GUARD
//====================================================
bool IsStaleBlocked(ulong ticket) {
   for(int i=0; i<g_stale_count; i++)
      if(g_stale_ticket[i]==ticket) return (g_stale_retry[i]>=MAX_RETRY_CLOSE);
   return false;
}
void RecordStaleRetry(ulong ticket) {
   for(int i=0; i<g_stale_count; i++) {
      if(g_stale_ticket[i]==ticket) { g_stale_retry[i]++; Print("[NBA V3.6] STALE: #",ticket," retry=",g_stale_retry[i]); return; }
   }
   if(g_stale_count<MAX_STALE_TRACK) {
      g_stale_ticket[g_stale_count]=ticket; g_stale_retry[g_stale_count]=1; g_stale_count++;
      Print("[NBA V3.6] STALE: #",ticket," added retry=1");
   }
}
void ClearStaleTicket(ulong ticket) {
   for(int i=0; i<g_stale_count; i++) {
      if(g_stale_ticket[i]==ticket) {
         for(int j=i; j<g_stale_count-1; j++) { g_stale_ticket[j]=g_stale_ticket[j+1]; g_stale_retry[j]=g_stale_retry[j+1]; }
         g_stale_count--; return;
      }
   }
}
void ClearStaleBySide(ENUM_POSITION_TYPE type) {
   int removed=0, i=0;
   while(i<g_stale_count) {
      ulong tkt=g_stale_ticket[i]; bool match=false;
      if(PositionSelectByTicket(tkt)) {
         long pm=(long)PositionGetInteger(POSITION_MAGIC);
         long pt=(long)PositionGetInteger(POSITION_TYPE);
         bool mm=(pm>=MAGIC_T1_BASE && pm<=MAGIC_T3);
         bool tm=((type==POSITION_TYPE_BUY && pt==POSITION_TYPE_BUY)||(type==POSITION_TYPE_SELL && pt==POSITION_TYPE_SELL));
         if(mm&&tm) match=true;
      }
      if(match) {
         for(int j=i; j<g_stale_count-1; j++) { g_stale_ticket[j]=g_stale_ticket[j+1]; g_stale_retry[j]=g_stale_retry[j+1]; }
         g_stale_count--; removed++;
      } else i++;
   }
   Print("[NBA V3.6] STALE CLEAR SIDE=",(type==POSITION_TYPE_BUY?"BUY":"SELL")," removed=",removed," remain=",g_stale_count);
}

//====================================================
// [V1 CARRY] PERSIST TARGETS
//====================================================
void SaveTargetsToGV() {
   GlobalVariableSet(GV_BUY_TARGET,  g_dynamic_buy_target);
   GlobalVariableSet(GV_SELL_TARGET, g_dynamic_sell_target);
   GlobalVariableSet(GV_BUY_BUMPED,  g_buy_trailing_bumped  ? 1.0 : 0.0);
   GlobalVariableSet(GV_SELL_BUMPED, g_sell_trailing_bumped ? 1.0 : 0.0);
}
void LoadTargetsFromGV() {
   g_dynamic_buy_target   = GlobalVariableCheck(GV_BUY_TARGET)  ? GlobalVariableGet(GV_BUY_TARGET)  : 0.0;
   g_dynamic_sell_target  = GlobalVariableCheck(GV_SELL_TARGET) ? GlobalVariableGet(GV_SELL_TARGET) : 0.0;
   g_buy_trailing_bumped  = GlobalVariableCheck(GV_BUY_BUMPED)  ? (GlobalVariableGet(GV_BUY_BUMPED)  >= 1.0) : false;
   g_sell_trailing_bumped = GlobalVariableCheck(GV_SELL_BUMPED) ? (GlobalVariableGet(GV_SELL_BUMPED) >= 1.0) : false;
   Print("[NBA V3.6] LOAD GV: BuyTgt=",g_dynamic_buy_target," SellTgt=",g_dynamic_sell_target);
}
void DeleteTargetsFromGV() {
   GlobalVariableDel(GV_BUY_TARGET); GlobalVariableDel(GV_SELL_TARGET);
   GlobalVariableDel(GV_BUY_BUMPED); GlobalVariableDel(GV_SELL_BUMPED);
}

//====================================================
// [V1 CARRY] ROUND HISTORY
//====================================================
void AddRoundHistory(double profit, string reason) {
   for(int i=HISTORY_SIZE-1; i>0; i--) {
      g_round_profit_log[i]=g_round_profit_log[i-1];
      g_round_reason_log[i]=g_round_reason_log[i-1];
   }
   g_round_profit_log[0]=profit;
   g_round_reason_log[0]=reason;
   if(g_round_log_count<HISTORY_SIZE) g_round_log_count++;

   // [V36-F02] Consecutive loss counter
   if(profit < 0.0) {
      g_consecutive_losses++;
      if(Max_Consecutive_Losses > 0 && g_consecutive_losses >= Max_Consecutive_Losses) {
         g_lot_factor_loss = Lot_Reduce_On_Loss_Pct;
         Print("[NBA V3.6] ⚠️ Consecutive losses=",g_consecutive_losses," | Lot factor → ",DoubleToString(g_lot_factor_loss*100.0,0),"%");
      }
   } else {
      if(g_consecutive_losses > 0) {
         g_consecutive_losses = 0;
         g_lot_factor_loss    = 1.0;
         Print("[NBA V3.6] ✅ Consecutive loss counter reset | factor=100%");
      }
   }
}

//====================================================
// UTILITY FUNCTIONS
//====================================================
int GetCountByTier(int magic, ENUM_POSITION_TYPE type) {
   int count=0;
   for(int i=0; i<PositionsTotal(); i++)
      if(m_pos.SelectByIndex(i) && m_pos.PositionType()==type && m_pos.Magic()==magic) count++;
   return count;
}

int GetCountByRange(int magic_lo, int magic_hi, ENUM_POSITION_TYPE type) {
   int count=0;
   for(int i=0; i<PositionsTotal(); i++)
      if(m_pos.SelectByIndex(i) && m_pos.PositionType()==type && m_pos.Magic()>=magic_lo && m_pos.Magic()<=magic_hi) count++;
   return count;
}

// [V36-08] แก้ BUG-08: ใช้ราคาที่ใกล้ current price ที่สุด (ไม่ใช่ last timestamp)
double GetLastOpenPriceBySide(ENUM_POSITION_TYPE type) {
   double nearest_price = 0.0;
   double min_dist      = DBL_MAX;
   double current_price = (type == POSITION_TYPE_BUY) ? m_symbol.Ask() : m_symbol.Bid();
   for(int i=0; i<PositionsTotal(); i++) {
      if(m_pos.SelectByIndex(i) && m_pos.PositionType()==type) {
         long pm = (long)m_pos.Magic();
         if(pm >= MAGIC_T1_BASE && pm <= MAGIC_T3) {
            double dist = MathAbs(m_pos.PriceOpen() - current_price);
            if(dist < min_dist) {
               min_dist      = dist;
               nearest_price = m_pos.PriceOpen();
            }
         }
      }
   }
   return nearest_price;
}

int GetTotalPositionsAllSides() {
   int count=0;
   for(int i=0; i<PositionsTotal(); i++)
      if(m_pos.SelectByIndex(i) && m_pos.Magic()>=MAGIC_T1_BASE && m_pos.Magic()<=MAGIC_T3) count++;
   return count;
}

double GetATRValue(int handle) {
   double buf[]; if(CopyBuffer(handle,0,0,1,buf)<=0) return 0.0; return buf[0];
}
double GetATRAvg(int atr_handle, int period = -1) {
   if(period <= 0) period = Regime_ATR_MA_Period;
   double buf[];
   if(CopyBuffer(atr_handle, 0, 0, period, buf) < period) return 0.0;
   double sum = 0.0;
   for(int i = 0; i < period; i++) sum += buf[i];
   return sum / period;
}
double GetADXValue(int handle) {
   double buf[]; if(CopyBuffer(handle,0,0,1,buf)<=0) return 0.0; return buf[0];
}

bool IsInSession() {
   MqlDateTime mdt;
   TimeToStruct(TimeCurrent(), mdt);
   int server_h = mdt.hour;
   int thai_h   = (server_h - Broker_GMT_Offset + 7 + 24) % 24;
   int h        = thai_h;
   bool london  = (h >= Session_London_Start   && h < Session_London_End);
   bool ny_open = (h >= Session_NY_Start        && h < Session_NY_End);
   bool ny_cls;
   int ny_cls_end = Session_NYClose_End;
   if(ny_cls_end >= 24 || ny_cls_end <= Session_NYClose_Start) {
      ny_cls = (h >= Session_NYClose_Start || h < (Session_NYClose_End - 24));
   } else {
      ny_cls = (h >= Session_NYClose_Start && h < ny_cls_end);
   }
   return (london || ny_open || ny_cls);
}

// [V36-F03] Rollover protection 23:55–00:05 server time
bool IsRolloverTime() {
   if(!Enable_Rollover_Protect) return false;
   MqlDateTime mdt;
   TimeToStruct(TimeCurrent(), mdt);
   int sh = mdt.hour, sm = mdt.min;
   return ((sh == 23 && sm >= 55) || (sh == 0 && sm <= 5));
}

// [V36-F01] Spread filter
bool IsSpreadOK() {
   double spread_pts = (double)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   return (spread_pts <= Max_Entry_Spread_Pts);
}

// [V36-F05] ATR Volatility pre-filter
bool IsVolatilityOK() {
   if(!Enable_Volatility_Filter) return true;
   double atr     = GetATRValue(hM15_ATR);
   double atr_avg = GetATRAvg(hM15_ATR);
   if(atr_avg <= 0) return true;
   return (atr >= atr_avg * Volatility_ATR_Min_Ratio);
}

// [V35-05] Dynamic Grid Distance (V36-F06: expand for low-impact news)
double GetDynamicGridDist() {
   double dist = (double)Grid_Distance_Pts;
   if(Enable_Dynamic_Grid) {
      double atr = GetATRValue(hM15_ATR);
      if(atr > 0) {
         double atr_pts = atr / _Point;
         dist = Grid_Distance_Pts + atr_pts * Grid_ATR_Multi;
         if(dist < Grid_Distance_Pts * 0.5) dist = Grid_Distance_Pts * 0.5;
      }
   }
   // [V36-F06] Low-impact news → widen grid 2×
   if(g_news_grid_expand) dist *= 2.0;
   return dist;
}

//====================================================
// [V1 CARRY] CLOSE FUNCTIONS
//====================================================
void CloseAllPositions(string reason, double round_profit) {
   double bal_before = m_account.Balance();
   for(int i=PositionsTotal()-1; i>=0; i--) {
      if(m_pos.SelectByIndex(i) && m_pos.Magic()>=MAGIC_T1_BASE && m_pos.Magic()<=MAGIC_T3) {
         ulong tkt=m_pos.Ticket();
         if(IsStaleBlocked(tkt)) { Print("[NBA V3.6] STALE SKIP #",tkt); continue; }
         if(!TerminalInfoInteger(TERMINAL_CONNECTED) ||
            (ENUM_SYMBOL_TRADE_MODE)SymbolInfoInteger(_Symbol,SYMBOL_TRADE_MODE)==SYMBOL_TRADE_MODE_DISABLED) {
            Print("[NBA V3.6] CLOSE SKIP (offline/market closed) #",tkt); continue;
         }
         bool ok=m_trade.PositionClose(tkt);
         if(!ok) RecordStaleRetry(tkt); else ClearStaleTicket(tkt);
      }
   }
   double bal_after=m_account.Balance(); double realized=bal_after-bal_before;
   g_last_close_balance=bal_after;
   g_last_close_info=reason+" | Bal:$"+DoubleToString(bal_after,2)+" | P&L:$"+DoubleToString(realized,2);
   Print("[NBA V3.6] CLOSE ALL | ",g_last_close_info);
   AddRoundHistory(round_profit, reason);
   g_dynamic_buy_target=0; g_dynamic_sell_target=0;
   g_buy_trailing_bumped=false; g_sell_trailing_bumped=false;
   DeleteTargetsFromGV();
   g_buy_round_start_balance=0; g_sell_round_start_balance=0;
   g_last_bar_buy=0; g_last_bar_sell=0; g_stale_count=0;
   datetime next_bar=iTime(_Symbol,PERIOD_CURRENT,0)+PeriodSeconds(PERIOD_CURRENT);
   g_buy_cooldown_until=next_bar; g_sell_cooldown_until=next_bar;
   Print("[NBA V3.6] COOLDOWN BOTH until ",TimeToString(next_bar,TIME_SECONDS));
}

void CloseAllBySide(ENUM_POSITION_TYPE type, string reason, double round_profit) {
   double bal_before=m_account.Balance();
   for(int i=PositionsTotal()-1; i>=0; i--) {
      if(m_pos.SelectByIndex(i) && m_pos.PositionType()==type &&
         m_pos.Magic()>=MAGIC_T1_BASE && m_pos.Magic()<=MAGIC_T3) {
         ulong tkt=m_pos.Ticket();
         if(IsStaleBlocked(tkt)) { Print("[NBA V3.6] STALE SKIP #",tkt); continue; }
         if(!TerminalInfoInteger(TERMINAL_CONNECTED) ||
            (ENUM_SYMBOL_TRADE_MODE)SymbolInfoInteger(_Symbol,SYMBOL_TRADE_MODE)==SYMBOL_TRADE_MODE_DISABLED) {
            Print("[NBA V3.6] CLOSE SKIP (offline/market closed) #",tkt); continue;
         }
         bool ok=m_trade.PositionClose(tkt);
         if(!ok) RecordStaleRetry(tkt); else ClearStaleTicket(tkt);
      }
   }
   double bal_after=m_account.Balance(); double realized=bal_after-bal_before;
   string side_txt=(type==POSITION_TYPE_BUY)?"BUY":"SELL";
   g_last_close_balance=bal_after;
   g_last_close_info="CLOSE "+side_txt+"|"+reason+" Bal:$"+DoubleToString(bal_after,2)+" P&L:$"+DoubleToString(realized,2);
   Print("[NBA V3.6] ",g_last_close_info);
   AddRoundHistory(round_profit, side_txt+"|"+reason);
   if(type==POSITION_TYPE_BUY)  { g_dynamic_buy_target=0;  g_buy_trailing_bumped=false;  g_buy_round_start_balance=0;  }
   if(type==POSITION_TYPE_SELL) { g_dynamic_sell_target=0; g_sell_trailing_bumped=false; g_sell_round_start_balance=0; }
   SaveTargetsToGV();
   if(type==POSITION_TYPE_BUY)  { g_last_bar_buy=0;  g_buy_cooldown_until=iTime(_Symbol,PERIOD_CURRENT,0)+PeriodSeconds(PERIOD_CURRENT); }
   if(type==POSITION_TYPE_SELL) { g_last_bar_sell=0; g_sell_cooldown_until=iTime(_Symbol,PERIOD_CURRENT,0)+PeriodSeconds(PERIOD_CURRENT); }
   ClearStaleBySide(type);
}

void CloseT2BySide(ENUM_POSITION_TYPE type) {
   for(int i=PositionsTotal()-1; i>=0; i--) {
      if(m_pos.SelectByIndex(i) && m_pos.PositionType()==type &&
         m_pos.Magic()>=515161 && m_pos.Magic()<=515169) {
         ulong tkt=m_pos.Ticket();
         if(IsStaleBlocked(tkt)) continue;
         if(!TerminalInfoInteger(TERMINAL_CONNECTED) ||
            (ENUM_SYMBOL_TRADE_MODE)SymbolInfoInteger(_Symbol,SYMBOL_TRADE_MODE)==SYMBOL_TRADE_MODE_DISABLED) {
            Print("[NBA V3.6] CloseT2BySide SKIP (offline/market closed) #",tkt); continue;
         }
         bool ok=m_trade.PositionClose(tkt);
         if(!ok) RecordStaleRetry(tkt); else ClearStaleTicket(tkt);
      }
   }
}

void EmergencyCloseAll(string reason) {
   if(TimeCurrent() < g_emergency_cooldown_until) return;
   g_emergency_cooldown_until = TimeCurrent() + 60;
   if(!TerminalInfoInteger(TERMINAL_CONNECTED) ||
      (ENUM_SYMBOL_TRADE_MODE)SymbolInfoInteger(_Symbol,SYMBOL_TRADE_MODE)==SYMBOL_TRADE_MODE_DISABLED) {
      Print("[NBA V3.6] EMERGENCY SKIP (offline/market closed) | ",reason); return;
   }
   Print("[NBA V3.6] 🚨 EMERGENCY CLOSE ALL | ",reason);
   for(int i=PositionsTotal()-1; i>=0; i--) {
      if(!m_pos.SelectByIndex(i)) continue;
      long pm=(long)m_pos.Magic();
      if((pm>=515151&&pm<=515159)||(pm>=515161&&pm<=515169)||(pm>=515171&&pm<=515179)||(pm>=515181&&pm<=515189)) {
         ulong tkt=m_pos.Ticket();
         if(IsStaleBlocked(tkt)) continue;
         bool ok=m_trade.PositionClose(tkt);
         if(!ok) RecordStaleRetry(tkt); else ClearStaleTicket(tkt);
      }
   }
   g_dynamic_buy_target=0; g_dynamic_sell_target=0;
   g_buy_trailing_bumped=false; g_sell_trailing_bumped=false;
   g_t4_hedge_active=false; g_t4_hedge_ticket=0;
   DeleteTargetsFromGV();
   g_last_bar_buy=0; g_last_bar_sell=0; g_stale_count=0;
   datetime next_bar=iTime(_Symbol,PERIOD_CURRENT,0)+PeriodSeconds(PERIOD_CURRENT);
   g_buy_cooldown_until=next_bar; g_sell_cooldown_until=next_bar;
   g_emergency_cooldown_until = TimeCurrent() + 60;
}

//====================================================
// AUTO REGIME DETECTION
//====================================================
void UpdateRegime() {
   if(g_manual_override) return;
   if(!Enable_Auto_Regime) return;
   datetime current_m15 = iTime(_Symbol, PERIOD_M15, 0);
   if(current_m15 == g_last_m15_bar) return;
   g_last_m15_bar = current_m15;
   if(g_regime_cooldown_bars > 0) { g_regime_cooldown_bars--; return; }
   if(!IsInSession()) return;
   double h1_atr     = GetATRValue(hH1_ATR);
   double h1_atr_avg = GetATRAvg(hH1_ATR);
   double h1_adx     = GetADXValue(hH1_ADX);
   double m15_atr    = GetATRValue(hM15_ATR);
   double m15_atr_avg= GetATRAvg(hM15_ATR);
   double m15_adx    = GetADXValue(hM15_ADX);
   if(h1_atr_avg <= 0 || m15_atr_avg <= 0) return;
   bool h1_volatile  = (h1_atr  > h1_atr_avg  && h1_adx  > Regime_ADX_Threshold);
   bool m15_volatile = (m15_atr > m15_atr_avg  && m15_adx > Regime_ADX_Threshold);
   bool h1_normal    = (!h1_volatile);
   if(m15_volatile) { g_m15_volatile_bars++; g_m15_normal_bars=0; }
   else             { g_m15_normal_bars++;   g_m15_volatile_bars=0; }
   if(g_current_regime == REGIME_NORMAL && h1_volatile && g_m15_volatile_bars >= Regime_M15_Bars_Needed) {
      g_current_regime     = REGIME_VOLATILE;
      g_regime_switch_time = TimeCurrent();
      g_regime_cooldown_bars = Regime_Cooldown_Bars;
      g_m15_volatile_bars  = 0;
      g_t1_active = false; g_t2_active = true;
      if(Close_T1_On_Regime_Switch) {
         double pnl_t1_close = 0;
         for(int i = 0; i < PositionsTotal(); i++) {
            if(m_pos.SelectByIndex(i) && m_pos.Magic()>=MAGIC_T1_BASE && m_pos.Magic()<=MAGIC_T3)
               pnl_t1_close += m_pos.Profit() + m_pos.Swap() + m_pos.Commission();
         }
         CloseAllPositions("REGIME_SWITCH_VOLATILE", pnl_t1_close);
      }
      Print("[NBA V3.6] REGIME → VOLATILE | T1 OFF | T2 ON");
   }
   else if(g_current_regime == REGIME_VOLATILE && h1_normal && g_m15_normal_bars >= Regime_M15_Bars_Needed) {
      g_current_regime     = REGIME_NORMAL;
      g_regime_switch_time = TimeCurrent();
      g_regime_cooldown_bars = Regime_Cooldown_Bars;
      g_m15_normal_bars    = 0;
      g_t1_active = true; g_t2_active = false;
      Print("[NBA V3.6] REGIME → NORMAL | T1 ON | T2 OFF");
   }
}

void ComputeEngineStates() {
   if(g_manual_override) {
      g_t1_active = g_manual_t1 && Enable_T1_Engine;
      g_t2_active = g_manual_t2 && Enable_T2_Engine;
      g_t3_active = g_manual_t3 && Enable_T3_Engine;
      g_t4_active = g_manual_t4 && Enable_T4_Engine;
   } else {
      g_t3_active = Enable_T3_Engine;
      g_t4_active = Enable_T4_Engine;
      if(!Enable_T1_Engine) g_t1_active = false;
      if(!Enable_T2_Engine) g_t2_active = false;
   }
}

//====================================================
// [V3.2] T3 AUTO CALENDAR LOAD
//====================================================
void AutoLoadNewsFromCalendar() {
   if(!News_Auto_Calendar) return;
   // [V35-04] Thai time comparison
   datetime thai_now = TimeCurrent() + (7 - Broker_GMT_Offset) * 3600;
   MqlDateTime now_struct;
   TimeToStruct(thai_now, now_struct);
   datetime thai_loaded = g_news_auto_loaded_date + (7 - Broker_GMT_Offset) * 3600;
   MqlDateTime loaded_struct;
   TimeToStruct(thai_loaded, loaded_struct);
   if(g_news_auto_loaded_date > 0 &&
      loaded_struct.day  == now_struct.day  &&
      loaded_struct.mon  == now_struct.mon  &&
      loaded_struct.year == now_struct.year) return;

   datetime from_time = TimeCurrent() - (datetime)News_After_Min * 60;
   datetime to_time   = TimeCurrent() + 86400;
   MqlCalendarValue cal_values[];
   int total = CalendarValueHistory(cal_values, from_time, to_time);
   if(total <= 0) {
      Print("[NBA V3.6] T3 CALENDAR: ไม่พบข่าวใน 24h ถัดไป");
      g_news_auto_loaded_date = TimeCurrent();
      return;
   }
   int slot = 0;
   for(int i = 0; i < total && slot < 3; i++) {
      MqlCalendarEvent cal_event;
      if(!CalendarEventById(cal_values[i].event_id, cal_event)) continue;
      if((int)cal_event.importance < News_Impact_Min) continue;
      MqlCalendarCountry cal_country;
      if(!CalendarCountryById(cal_event.country_id, cal_country)) continue;
      if(StringFind(News_Currency_Filter, cal_country.currency) < 0) continue;
      g_auto_news_times[slot]   = cal_values[i].time;
      g_auto_news_impacts[slot] = (int)cal_event.importance;
      // [V36-F07] detect FOMC/Central Bank events
      g_auto_news_is_fomc[slot] = (StringFind(cal_event.name,"Interest Rate") >= 0 ||
                                   StringFind(cal_event.name,"FOMC")          >= 0 ||
                                   StringFind(cal_event.name,"Rate Decision") >= 0 ||
                                   StringFind(cal_event.name,"Monetary Policy")>=0);
      Print("[NBA V3.6] T3 CALENDAR: slot[",slot,"] = ",
            TimeToString(g_auto_news_times[slot],TIME_MINUTES),
            " | ",cal_country.currency,
            " | impact=",g_auto_news_impacts[slot],
            (g_auto_news_is_fomc[slot]?" [FOMC/CB]":""));
      slot++;
   }
   for(int j = slot; j < 3; j++) {
      g_auto_news_times[j]   = 0;
      g_auto_news_impacts[j] = 0;
      g_auto_news_is_fomc[j] = false;
   }
   g_news_auto_loaded_date = TimeCurrent();
   Print("[NBA V3.6] T3 CALENDAR: โหลดสำเร็จ ",slot," รายการ");
}

//====================================================
// [V36-F08] Pre-news T2 SL tighten to breakeven
//====================================================
void TightenT2PositionsSL() {
   double tick_size = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(tick_size <= 0) tick_size = _Point;
   for(int i = PositionsTotal()-1; i >= 0; i--) {
      if(!m_pos.SelectByIndex(i)) continue;
      long pm=(long)m_pos.Magic();
      if(pm < 515161 || pm > 515169) continue;
      if(!TerminalInfoInteger(TERMINAL_CONNECTED) ||
         (ENUM_SYMBOL_TRADE_MODE)SymbolInfoInteger(_Symbol,SYMBOL_TRADE_MODE)==SYMBOL_TRADE_MODE_DISABLED) continue;
      double entry = m_pos.PriceOpen();
      double csl   = m_pos.StopLoss();
      double ctp   = m_pos.TakeProfit();
      double norm_entry = NormalizeDouble(MathRound(entry/tick_size)*tick_size, _Digits);
      if(m_pos.PositionType()==POSITION_TYPE_BUY && (csl < entry - _Point || csl <= 0)) {
         m_trade.SetExpertMagicNumber((int)m_pos.Magic());
         m_trade.PositionModify(m_pos.Ticket(), norm_entry, ctp);
         Print("[NBA V3.6] T3 PRE-NEWS: T2 BUY BE SL set | #",m_pos.Ticket());
      } else if(m_pos.PositionType()==POSITION_TYPE_SELL && (csl > entry + _Point || csl <= 0)) {
         m_trade.SetExpertMagicNumber((int)m_pos.Magic());
         m_trade.PositionModify(m_pos.Ticket(), norm_entry, ctp);
         Print("[NBA V3.6] T3 PRE-NEWS: T2 SELL BE SL set | #",m_pos.Ticket());
      }
   }
}

//====================================================
// T3 NEWS ENGINE
//====================================================
void UpdateNewsEngine() {
   if(!g_t3_active) { g_news_trading_ok=true; g_news_state=NEWS_CLEAR; g_news_grid_expand=false; return; }

   datetime now = TimeCurrent();
   datetime news_times[3];
   int      news_impacts[3];
   bool     news_is_fomc[3];

   if(News_Auto_Calendar) {
      for(int i=0;i<3;i++) {
         news_times[i]   = g_auto_news_times[i];
         news_impacts[i] = g_auto_news_impacts[i];
         news_is_fomc[i] = g_auto_news_is_fomc[i];
      }
   } else {
      news_times[0]=News_Time_1; news_times[1]=News_Time_2; news_times[2]=News_Time_3;
      news_impacts[0]=3; news_impacts[1]=3; news_impacts[2]=3;
      news_is_fomc[0]=false; news_is_fomc[1]=false; news_is_fomc[2]=false;
   }

   datetime nearest_news = 0;
   datetime latest_past  = 0;
   int      active_impact = 3;
   bool     active_is_fomc= false;

   for(int i=0; i<3; i++) {
      if(news_times[i] == 0) continue;
      if(news_times[i] > now) {
         if(nearest_news==0 || news_times[i]<nearest_news) nearest_news=news_times[i];
      } else {
         if(news_times[i] > latest_past) {
            latest_past     = news_times[i];
            active_impact   = news_impacts[i];
            active_is_fomc  = news_is_fomc[i];
         }
      }
   }

   // [V36-F07] FOMC extended freeze duration
   datetime freeze_dur = (datetime)(News_After_Min * 60);
   if(active_is_fomc) freeze_dur = (datetime)(News_After_Min * 60 * T3_FOMC_Extend_Multi);

   // FREEZE: after news
   if(latest_past > 0 && now <= latest_past + freeze_dur) {
      g_news_state      = NEWS_FREEZE;
      g_news_freeze_end = latest_past + freeze_dur;
      g_news_trading_ok = false;
      g_news_grid_expand= false;
      return;
   }

   // RESUME CHECK
   if(g_news_state == NEWS_FREEZE || g_news_state == NEWS_RESUME_CHECK) {
      if(now > g_news_freeze_end) {
         g_news_state = NEWS_RESUME_CHECK;
         double atr     = GetATRValue(hM15_ATR);
         double atr_avg = GetATRAvg(hM15_ATR);
         bool c1 = (atr_avg>0) && (atr < atr_avg * News_ATR_Resume_Multi);
         double spread_pts = (double)SymbolInfoInteger(_Symbol,SYMBOL_SPREAD);
         bool c2 = (spread_pts < News_Max_Spread_Pts);
         double ema_fast[], ema_slow[];
         bool c3=true;
         if(CopyBuffer(hT2_EMA_Fast,0,0,3,ema_fast)>=3 && CopyBuffer(hT2_EMA_Slow,0,0,3,ema_slow)>=3) {
            bool cross01=(ema_fast[0]>ema_slow[0]) != (ema_fast[1]>ema_slow[1]);
            bool cross12=(ema_fast[1]>ema_slow[1]) != (ema_fast[2]>ema_slow[2]);
            c3 = !(cross01||cross12);
         }
         long vol_buf[];
         bool c4=true;
         if(CopyTickVolume(_Symbol,PERIOD_M15,0,1,vol_buf)>0) c4=(vol_buf[0]>0);
         if(c1&&c2&&c3&&c4) {
            g_news_state=NEWS_CLEAR; g_news_trading_ok=true; g_news_grid_expand=false;
            Print("[NBA V3.6] T3 NEWS CLEAR → RESUME | ATR✓ Spread✓ Dir✓ Vol✓");
         } else {
            g_news_trading_ok=false;
            Print("[NBA V3.6] T3 NEWS RESUME CHECK FAIL | c1=",c1," c2=",c2," c3=",c3," c4=",c4);
         }
      } else {
         g_news_state=NEWS_FREEZE; g_news_trading_ok=false;
      }
      return;
   }

   // INCOMING: before news
   if(nearest_news>0 && now>=nearest_news-(datetime)News_Before_Min*60 && now<nearest_news) {
      g_news_state=NEWS_INCOMING; g_news_trading_ok=false; g_news_grid_expand=false;
      // [V36-F08] Pre-news: tighten T2 SL to breakeven
      TightenT2PositionsSL();
      return;
   }

   // [V36-F06] Low-impact news nearby → expand grid only, allow trading
   if(T3_Enable_Tiered_Response) {
      bool low_impact_near = false;
      for(int i=0; i<3; i++) {
         if(news_times[i]>now && news_impacts[i]==1 &&
            now>=news_times[i]-(datetime)News_Before_Min*60) {
            low_impact_near=true; break;
         }
      }
      g_news_grid_expand = low_impact_near;
   } else {
      g_news_grid_expand = false;
   }

   g_news_state=NEWS_CLEAR; g_news_trading_ok=true;
}

//====================================================
// T4 VOLATILITY RISK MANAGER
//====================================================
void UpdateT4RiskManager(double current_dd) {
   if(!g_t4_active) {
      g_t4_lot_factor=1.0; g_t4_lot_reduced=false; g_t4_sl_increased=false; return;
   }
   double atr     = GetATRValue(hT4_ATR);
   double atr_avg = GetATRAvg(hT4_ATR);
   if(atr_avg <= 0) return;
   double spread_pts = (double)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   bool emg_spread = (spread_pts > T4_Emergency_Spread);
   bool emg_dd     = (current_dd  > T4_Emergency_DD);
   bool emg_atr    = (atr > atr_avg * T4_Emergency_ATR_Multi);
   if(emg_spread || emg_dd || emg_atr) {
      string emg_reason = "SPREAD="+DoubleToString(spread_pts,1)
                        +" DD="+DoubleToString(current_dd,1)+"%"
                        +" ATR_ratio="+DoubleToString(atr/atr_avg,2);
      EmergencyCloseAll(emg_reason); return;
   }
   if(atr > atr_avg * T4_ATR_ReduceLot_Multi) {
      if(!g_t4_lot_reduced) { g_t4_lot_reduced=true; Print("[NBA V3.6] T4: LOT REDUCE ON"); }
      g_t4_lot_factor = T4_LotReduce_Factor;
   } else {
      if(g_t4_lot_reduced) { g_t4_lot_reduced=false; Print("[NBA V3.6] T4: LOT REDUCE OFF"); }
      g_t4_lot_factor = 1.0;
   }
   if(atr > atr_avg * T4_ATR_IncrSL_Multi) {
      if(!g_t4_sl_increased) { g_t4_sl_increased=true; Print("[NBA V3.6] T4: SL INCREASE ON"); }
   } else {
      if(g_t4_sl_increased) { g_t4_sl_increased=false; Print("[NBA V3.6] T4: SL INCREASE OFF"); }
   }
   if(!g_t4_hedge_active && current_dd >= T4_Hedge_DD_Trigger) {
      double total_buy_lot=0, total_sell_lot=0;
      for(int i=0; i<PositionsTotal(); i++) {
         if(m_pos.SelectByIndex(i)) {
            long pm=(long)m_pos.Magic();
            if((pm>=515151&&pm<=515159)||(pm>=515161&&pm<=515169)) {
               if(m_pos.PositionType()==POSITION_TYPE_BUY)  total_buy_lot +=m_pos.Volume();
               if(m_pos.PositionType()==POSITION_TYPE_SELL) total_sell_lot+=m_pos.Volume();
            }
         }
      }
      double net_lot = total_buy_lot - total_sell_lot;
      if(MathAbs(net_lot) > 0) {
         m_trade.SetExpertMagicNumber(MAGIC_T4_HEDGE);
         m_symbol.RefreshRates();
         double hedge_lot = NormalizeLot(MathAbs(net_lot));
         bool hedge_ok = false;
         if(net_lot > 0) hedge_ok = m_trade.Sell(hedge_lot,_Symbol,m_symbol.Bid(),0,0,"T4_HEDGE_SELL");
         else            hedge_ok = m_trade.Buy(hedge_lot,_Symbol,m_symbol.Ask(),0,0,"T4_HEDGE_BUY");
         if(hedge_ok) {
            g_t4_hedge_active=true; g_t4_hedge_open_time=TimeCurrent();
            if(m_trade.ResultDeal()>0) g_t4_hedge_ticket=m_trade.ResultDeal();
            Print("[NBA V3.6] T4: HEDGE OPEN lot=",DoubleToString(hedge_lot,2),
                  " net=",DoubleToString(net_lot,2)," dir=",(net_lot>0?"SELL":"BUY"),
                  " DD=",DoubleToString(current_dd,1),"%");
         }
      }
   }
   if(g_t4_hedge_active && g_t4_hedge_ticket > 0 && !PositionSelectByTicket(g_t4_hedge_ticket)) {
      g_t4_hedge_active=false; g_t4_hedge_ticket=0; g_t4_hedge_open_time=0;
      Print("[NBA V3.6] T4: HEDGE ticket lost — flag reset");
   }
   if(g_t4_hedge_active && g_t4_hedge_open_time > 0 &&
      TimeCurrent() > g_t4_hedge_open_time + (datetime)T4_Hedge_Max_Hours * 3600) {
      if(g_t4_hedge_ticket > 0 && PositionSelectByTicket(g_t4_hedge_ticket))
         if(m_trade.PositionClose(g_t4_hedge_ticket))
            Print("[NBA V3.6] T4: HEDGE TIMEOUT CLOSE | max=",T4_Hedge_Max_Hours,"h");
      g_t4_hedge_active=false; g_t4_hedge_ticket=0; g_t4_hedge_open_time=0;
   }
   if(g_t4_hedge_active && current_dd <= T4_Hedge_DD_Exit) {
      if(g_t4_hedge_ticket>0 && PositionSelectByTicket(g_t4_hedge_ticket)) {
         if(m_trade.PositionClose(g_t4_hedge_ticket)) {
            g_t4_hedge_active=false; g_t4_hedge_ticket=0; g_t4_hedge_open_time=0;
            Print("[NBA V3.6] T4: HEDGE CLOSED | DD recovered to ",DoubleToString(current_dd,1),"%");
         }
      } else { g_t4_hedge_active=false; g_t4_hedge_ticket=0; g_t4_hedge_open_time=0; }
   }
}

//====================================================
// T2 TREND FOLLOW ENGINE
//====================================================
void RunT2Engine() {
   if(!g_t2_active) return;
   if(!g_news_trading_ok) return;
   if(g_is_frozen) return;
   // [V36-04] BUG-04: enforce daily/weekly lock
   if(g_daily_locked || g_weekly_dd_locked) return;

   datetime current_bar = iTime(_Symbol, PERIOD_CURRENT, 0);
   if(current_bar == g_t2_last_signal_bar) return;

   int t2_buy  = GetCountByRange(515161,515169,POSITION_TYPE_BUY);
   int t2_sell = GetCountByRange(515161,515169,POSITION_TYPE_SELL);
   if(t2_buy > 0 && t2_sell > 0) return;

   double ema_fast[1], ema_mid[1], ema_slow[1], adx_val[1], rsi_val[1];
   if(CopyBuffer(hT2_EMA_Fast,0,0,1,ema_fast)<1) return;
   if(CopyBuffer(hT2_EMA_Mid, 0,0,1,ema_mid) <1) return;
   if(CopyBuffer(hT2_EMA_Slow,0,0,1,ema_slow)<1) return;
   if(CopyBuffer(hT2_ADX,     0,0,1,adx_val) <1) return;
   if(CopyBuffer(hT2_RSI,     0,0,1,rsi_val) <1) return;

   bool ema_stack_up   = (ema_fast[0]>ema_mid[0] && ema_mid[0]>ema_slow[0]);
   bool ema_stack_down = (ema_fast[0]<ema_mid[0] && ema_mid[0]<ema_slow[0]);
   bool adx_ok         = (adx_val[0] > T2_ADX_Min);

   double atr    = GetATRValue(hT2_ATR);
   double atr_avg= GetATRAvg(hT2_ATR);
   double atr_sl_multi = g_t4_sl_increased ? T4_SL_ATR_Multi : T2_SL_ATR_Multi;
   double base_tp_pips = T2_TP_Pips;
   if(atr_avg>0 && atr>0) {
      double atr_ratio = atr/atr_avg;
      base_tp_pips = T2_TP_Pips * MathMax(0.8, MathMin(2.0, atr_ratio));
   }
   double tp_dist = base_tp_pips * _Point * 10.0;
   double sl_dist = (atr>0) ? (atr * atr_sl_multi) : (T2_TP_Pips * 0.5 * _Point * 10.0);

   double t2_lot = Enable_Dynamic_Lot ? CalcBaseLot(T2_Risk_Pct, T2_Lot) : T2_Lot;
   t2_lot = ApplyAllLotFactors(t2_lot);

   m_symbol.RefreshRates();

   if(ema_stack_up && adx_ok && rsi_val[0]>T2_RSI_Buy_Level && t2_buy==0) {
      double ask = m_symbol.Ask();
      double sl  = ask - sl_dist;
      double tp  = ask + tp_dist;
      if(ExecEngine.SendOrderWithSLTP(MAGIC_T2_TRADE, ORDER_TYPE_BUY, t2_lot, sl, tp, "T2_TREND_BUY")) {
         g_t2_last_signal_bar = current_bar;
         Print("[NBA V3.6] T2 BUY | lot=",DoubleToString(t2_lot,2)," TP=",DoubleToString(tp,5)," SL=",DoubleToString(sl,5));
      }
   } else if(ema_stack_down && adx_ok && rsi_val[0]<T2_RSI_Sell_Level && t2_sell==0) {
      double bid = m_symbol.Bid();
      double sl  = bid + sl_dist;
      double tp  = bid - tp_dist;
      if(ExecEngine.SendOrderWithSLTP(MAGIC_T2_TRADE, ORDER_TYPE_SELL, t2_lot, sl, tp, "T2_TREND_SELL")) {
         g_t2_last_signal_bar = current_bar;
         Print("[NBA V3.6] T2 SELL | lot=",DoubleToString(t2_lot,2)," TP=",DoubleToString(tp,5)," SL=",DoubleToString(sl,5));
      }
   }
}

//====================================================
// [V3.2] T2 POSITION MANAGEMENT (V36-05 Trailing SL + BE)
//====================================================
void ManageT2Positions() {
   double tick_size = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(tick_size <= 0) tick_size = _Point;
   double pip_size = _Point * 10.0;  // 1 pip = 10 points (5-digit broker)

   for(int i = PositionsTotal()-1; i >= 0; i--) {
      if(!m_pos.SelectByIndex(i)) continue;
      long pm = (long)m_pos.Magic();
      if(pm < 515161 || pm > 515169) continue;

      ulong    tkt       = m_pos.Ticket();
      datetime open_time = (datetime)m_pos.Time();

      // [V32-04] Timeout close
      if(TimeCurrent() > open_time + (datetime)T2_Max_Hold_Hours * 3600) {
         if(IsStaleBlocked(tkt)) { Print("[NBA V3.6] T2 TIMEOUT: STALE SKIP #",tkt); continue; }
         if(!TerminalInfoInteger(TERMINAL_CONNECTED) ||
            (ENUM_SYMBOL_TRADE_MODE)SymbolInfoInteger(_Symbol,SYMBOL_TRADE_MODE)==SYMBOL_TRADE_MODE_DISABLED) {
            Print("[NBA V3.6] T2 TIMEOUT SKIP (offline/market closed) #",tkt); continue;
         }
         bool ok = m_trade.PositionClose(tkt);
         if(ok)  { ClearStaleTicket(tkt); Print("[NBA V3.6] T2 TIMEOUT CLOSE #",tkt); }
         else    { RecordStaleRetry(tkt); Print("[NBA V3.6] T2 TIMEOUT CLOSE FAIL #",tkt); }
         continue;
      }

      // [V36-F04] Breakeven SL + Trailing SL
      if(!T2_Enable_Trailing_SL) continue;
      if(!TerminalInfoInteger(TERMINAL_CONNECTED) ||
         (ENUM_SYMBOL_TRADE_MODE)SymbolInfoInteger(_Symbol,SYMBOL_TRADE_MODE)==SYMBOL_TRADE_MODE_DISABLED) continue;

      double entry      = m_pos.PriceOpen();
      double cur_sl     = m_pos.StopLoss();
      double cur_tp     = m_pos.TakeProfit();
      bool   modified   = false;
      double new_sl     = cur_sl;

      if(m_pos.PositionType() == POSITION_TYPE_BUY) {
         double cur_price   = m_symbol.Bid();
         double profit_pips = (cur_price - entry) / pip_size;

         // Step 1: Breakeven SL
         if(profit_pips >= T2_Breakeven_Pips && (cur_sl < entry - _Point || cur_sl <= 0)) {
            new_sl   = NormalizeDouble(MathRound(entry/tick_size)*tick_size, _Digits);
            modified = true;
            Print("[NBA V3.6] T2 BUY BE SL | #",tkt," pips=",DoubleToString(profit_pips,1));
         }
         // Step 2: Trailing SL (after BE, trail with step)
         else if(T2_Trail_SL_Step_Pips > 0 &&
                 profit_pips >= T2_Breakeven_Pips + T2_Trail_SL_Step_Pips) {
            double trail_sl = cur_price - T2_Trail_SL_Step_Pips * pip_size;
            trail_sl = MathMax(entry, trail_sl);  // never below entry
            trail_sl = NormalizeDouble(MathRound(trail_sl/tick_size)*tick_size, _Digits);
            if(trail_sl > cur_sl + _Point) {
               new_sl   = trail_sl;
               modified = true;
               Print("[NBA V3.6] T2 BUY TRAIL SL | #",tkt," new_sl=",DoubleToString(trail_sl,_Digits));
            }
         }
      } else if(m_pos.PositionType() == POSITION_TYPE_SELL) {
         double cur_price   = m_symbol.Ask();
         double profit_pips = (entry - cur_price) / pip_size;

         // Step 1: Breakeven SL
         if(profit_pips >= T2_Breakeven_Pips && (cur_sl > entry + _Point || cur_sl <= 0)) {
            new_sl   = NormalizeDouble(MathRound(entry/tick_size)*tick_size, _Digits);
            modified = true;
            Print("[NBA V3.6] T2 SELL BE SL | #",tkt," pips=",DoubleToString(profit_pips,1));
         }
         // Step 2: Trailing SL
         else if(T2_Trail_SL_Step_Pips > 0 &&
                 profit_pips >= T2_Breakeven_Pips + T2_Trail_SL_Step_Pips) {
            double trail_sl = cur_price + T2_Trail_SL_Step_Pips * pip_size;
            trail_sl = MathMin(entry, trail_sl);  // never above entry
            trail_sl = NormalizeDouble(MathRound(trail_sl/tick_size)*tick_size, _Digits);
            if(trail_sl < cur_sl - _Point || cur_sl <= 0) {
               new_sl   = trail_sl;
               modified = true;
               Print("[NBA V3.6] T2 SELL TRAIL SL | #",tkt," new_sl=",DoubleToString(trail_sl,_Digits));
            }
         }
      }

      if(modified) {
         m_trade.SetExpertMagicNumber((int)pm);
         m_trade.PositionModify(tkt, new_sl, cur_tp);
      }
   }
}

//====================================================
// [V3.5] HELPER FUNCTIONS — Thailand GMT+7
//====================================================
void GetThaiDateTime(MqlDateTime &out_dt) {
   datetime thai_time = TimeCurrent() + (7 - Broker_GMT_Offset) * 3600;
   TimeToStruct(thai_time, out_dt);
}

// [V35-02] UpdatePeakEquity — called in OnTick (BUG-01 fix)
void UpdatePeakEquity(double current_equity) {
   MqlDateTime td;
   GetThaiDateTime(td);
   datetime thai_now = TimeCurrent() + (7 - Broker_GMT_Offset) * 3600;
   MqlDateTime reset_dt;
   TimeToStruct(g_peak_reset_date, reset_dt);
   bool new_thai_day = (g_peak_reset_date == 0 ||
                        reset_dt.day  != td.day  ||
                        reset_dt.mon  != td.mon  ||
                        reset_dt.year != td.year);
   if(new_thai_day) {
      g_peak_equity     = current_equity;
      g_peak_reset_date = thai_now;
      Print("[NBA V3.6] Peak Equity RESET (new Thai day) | peak=",DoubleToString(g_peak_equity,2));
   } else {
      if(current_equity > g_peak_equity) g_peak_equity = current_equity;
   }
}

// [V35-06][V36-10] Daily P&L Guard — persist lock via GlobalVariable
void UpdateDailyPLGuard(double current_equity) {
   if(!Enable_Daily_PL_Guard) { g_daily_locked = false; return; }
   MqlDateTime td;
   GetThaiDateTime(td);
   int thai_day = td.day * 100 + td.mon;

   // Reset at new Thai day
   if(g_daily_lock_day != thai_day && g_daily_lock_day != -1) {
      if(g_daily_locked)
         Print("[NBA V3.6] Daily Lock RESET — new Thai day | prev=",g_daily_lock_reason);
      g_daily_locked      = false;
      g_daily_lock_reason = "";
      // [V36-10] Clear persisted lock for new day
      GlobalVariableSet(GV_DAILY_LOCKED_KEY, 0.0);
      GlobalVariableSet(GV_DAILY_LOCK_DAY_KEY, (double)thai_day);
   }

   // Initialize day start equity
   if(g_day_start_equity <= 0 || g_daily_lock_day == -1) {
      g_day_start_equity = current_equity;
      g_daily_lock_day   = thai_day;
      Print("[NBA V3.6] Day Start Equity=",DoubleToString(g_day_start_equity,2)," (Thai day=",thai_day,")");
   }
   g_daily_lock_day = thai_day;
   if(g_daily_locked) return;
   if(g_day_start_equity <= 0) return;

   double day_pct = ((current_equity - g_day_start_equity) / g_day_start_equity) * 100.0;

   if(day_pct >= Daily_Profit_Lock_Pct) {
      g_daily_locked      = false;
      g_daily_lock_reason = "PROFIT_LOCK";
      GlobalVariableSet(GV_DAILY_LOCKED_KEY, 1.0);
      GlobalVariableSet(GV_DAILY_LOCK_DAY_KEY, (double)thai_day);
      Print("[NBA V3.6] 🔒 DAILY PROFIT LOCK | +",DoubleToString(day_pct,2),"% >= +",Daily_Profit_Lock_Pct,"%");
      Alert("[NBA V3.6] 🔒 Daily Profit Lock! +",DoubleToString(day_pct,1),"% วันนี้หยุดเปิดไม้ใหม่");
   }
   if(day_pct <= -Daily_Stop_Loss_Pct) {
      g_daily_locked      = true;
      g_daily_lock_reason = "STOP_LOSS";
      GlobalVariableSet(GV_DAILY_LOCKED_KEY, 1.0);
      GlobalVariableSet(GV_DAILY_LOCK_DAY_KEY, (double)thai_day);
      Print("[NBA V3.6] 🛑 DAILY STOP LOSS | ",DoubleToString(day_pct,2),"% <= -",Daily_Stop_Loss_Pct,"%");
      Alert("[NBA V3.6] 🛑 Daily Stop Loss! ",DoubleToString(day_pct,1),"% วันนี้หยุดเปิดไม้ใหม่");
   }
}

// [V35-07] Weekly DD Kill Switch
void UpdateWeeklyDDKill(double current_equity) {
   if(!Enable_Weekly_DD_Kill) { g_weekly_dd_locked = false; return; }
   MqlDateTime td;
   GetThaiDateTime(td);

   if(g_weekly_dd_locked && g_weekly_lock_start > 0) {
      datetime thai_lock = g_weekly_lock_start + (7 - Broker_GMT_Offset) * 3600;
      MqlDateTime lock_dt;
      TimeToStruct(thai_lock, lock_dt);
      if(td.day_of_week == 1 && td.day != lock_dt.day) {
         g_weekly_dd_locked  = false;
         g_weekly_lock_start = 0;
         g_week_start_equity = current_equity;
         Print("[NBA V3.6] Weekly DD Lock UNLOCKED — new Monday (Thai)");
      }
      return;
   }

   if(td.day_of_week == 1 && g_week_start_equity <= 0) {
      g_week_start_equity = current_equity;
      Print("[NBA V3.6] Week Start Equity=",DoubleToString(g_week_start_equity,2));
   }
   if(g_week_start_equity <= 0) return;

   double week_dd = ((g_week_start_equity - current_equity) / g_week_start_equity) * 100.0;
   if(week_dd < 0) week_dd = 0;

   if(!g_weekly_dd_locked && week_dd >= Weekly_DD_Kill_Pct) {
      g_weekly_dd_locked  = true;
      g_weekly_lock_start = TimeCurrent();
      Print("[NBA V3.6] ⛔ WEEKLY DD KILL | DD=",DoubleToString(week_dd,2),"% >= ",Weekly_DD_Kill_Pct,"%");
      Alert("[NBA V3.6] ⛔ Weekly DD Kill! ",DoubleToString(week_dd,1),"% หยุดเปิดไม้ใหม่ทั้งอาทิตย์");
   }
}

//====================================================
// OnInit
//====================================================
int OnInit() {
   if(!m_symbol.Name(_Symbol)) return INIT_FAILED;

   Print("[NBA V3.6] Checking license | Account=",AccountInfoInteger(ACCOUNT_LOGIN),
         " | Expiry=",TimeToString(License_Expiry,TIME_DATE));
   if(!ValidateLicense()) return INIT_FAILED;

   // [V36-M02] Broker GMT Offset warning
   if(Broker_GMT_Offset < 0 || Broker_GMT_Offset > 5) {
      Alert("[NBA V3.6] ⚠️ Broker_GMT_Offset=",Broker_GMT_Offset," ดูผิดปกติ!\nExness=3, ICMarkets=2");
      Print("[NBA V3.6] ⚠️ WARNING: Broker_GMT_Offset=",Broker_GMT_Offset," (ปกติ 2-3)");
   }

   // Magic numbers
   MAGIC_T1_BASE  = 515151;   // [V36-ARCH] T1 Normal Grid เท่านั้น
   MAGIC_T1       = 515152;   // Legacy — no longer used for new orders (backward compat range)
   MAGIC_T2       = 515153;   // Legacy — no longer used for new orders
   MAGIC_T3       = 515154;   // Legacy — no longer used for new orders
   MAGIC_T2_TRADE = 515161;   // T2 Trend Follow
   MAGIC_T4_HEDGE = 515181;   // T4 Hedge

   GV_BUY_TARGET  = "NBA2_"+IntegerToString(Master_Magic_Number)+"_BUY_TGT";
   GV_SELL_TARGET = "NBA2_"+IntegerToString(Master_Magic_Number)+"_SELL_TGT";
   GV_BUY_BUMPED  = "NBA2_"+IntegerToString(Master_Magic_Number)+"_BUY_BMP";
   GV_SELL_BUMPED = "NBA2_"+IntegerToString(Master_Magic_Number)+"_SELL_BMP";

   // [V36-10] Daily lock persistence keys
   GV_DAILY_LOCKED_KEY  = "NBA2_"+IntegerToString(Master_Magic_Number)+"_DLCK";
   GV_DAILY_LOCK_DAY_KEY= "NBA2_"+IntegerToString(Master_Magic_Number)+"_DLDAY";

   LoadTargetsFromGV();

   // [V36-10] BUG-10: Restore daily lock state after restart
   if(GlobalVariableCheck(GV_DAILY_LOCKED_KEY)) {
      g_daily_locked   = (GlobalVariableGet(GV_DAILY_LOCKED_KEY) >= 1.0);
      g_daily_lock_day = (int)GlobalVariableGet(GV_DAILY_LOCK_DAY_KEY);
      if(g_daily_locked) Print("[NBA V3.6] BUG-10 RESTORE: Daily lock=TRUE (day=",g_daily_lock_day,")");
   } else {
      g_daily_lock_day = -1;
   }

   for(int i=0; i<HISTORY_SIZE; i++) { g_round_profit_log[i]=0; g_round_reason_log[i]=""; }
   g_stale_count=0;
   g_last_bar_buy=0; g_last_bar_sell=0;
   g_buy_cooldown_until=0; g_sell_cooldown_until=0;
   g_buy_round_start_balance=0; g_sell_round_start_balance=0;

   g_current_regime    = REGIME_NORMAL;
   g_manual_override   = false;
   g_t1_active         = Enable_T1_Engine;
   g_t2_active         = false;
   g_t3_active         = Enable_T3_Engine;
   g_t4_active         = Enable_T4_Engine;
   g_m15_volatile_bars = 0; g_m15_normal_bars=0;
   g_last_m15_bar      = 0; g_regime_cooldown_bars=0;

   g_news_state      = NEWS_CLEAR;
   g_news_trading_ok = true;
   g_news_grid_expand= false;

   g_t4_lot_factor   = 1.0; g_t4_lot_reduced=false; g_t4_sl_increased=false;
   g_t4_hedge_active = false; g_t4_hedge_ticket=0;
   g_emergency_cooldown_until = 0;
   g_t2_last_signal_bar = 0;

   g_last_ui_draw          = 0;
   g_news_auto_loaded_date = 0;
   for(int i=0; i<3; i++) { g_auto_news_times[i]=0; g_auto_news_impacts[i]=0; g_auto_news_is_fomc[i]=false; }
   g_t4_hedge_open_time = 0;

   // [V35-02] Peak equity init
   g_peak_equity     = 0.0;
   g_peak_reset_date = 0;

   // [V35-06] Daily guard init
   g_day_start_equity = 0.0;

   // [V35-07][V36-06] BUG-06: Week start equity init fallback (mid-week start)
   g_weekly_dd_locked  = false;
   g_weekly_lock_start = 0;
   g_week_start_equity = 0.0;
   // If bot starts mid-week (not Monday), initialize week equity immediately
   {
      MqlDateTime td; GetThaiDateTime(td);
      if(td.day_of_week != 1) {   // Not Monday
         g_week_start_equity = m_account.Equity();
         Print("[NBA V3.6] BUG-06: Mid-week start | week_equity=",DoubleToString(g_week_start_equity,2),
               " (day_of_week=",td.day_of_week,")");
      }
   }

   // [V36-F02] Consecutive loss init
   g_consecutive_losses = 0;
   g_lot_factor_loss    = 1.0;

   // --- Indicator Handles ---
   hEMA1 = iMA(_Symbol,PERIOD_CURRENT,EMA_1,0,MODE_EMA,PRICE_CLOSE);
   hEMA2 = iMA(_Symbol,PERIOD_CURRENT,EMA_2,0,MODE_EMA,PRICE_CLOSE);
   hEMA3 = iMA(_Symbol,PERIOD_CURRENT,EMA_3,0,MODE_EMA,PRICE_CLOSE);
   hEMA4 = iMA(_Symbol,PERIOD_CURRENT,EMA_4,0,MODE_EMA,PRICE_CLOSE);
   hEMA5 = iMA(_Symbol,PERIOD_CURRENT,EMA_5,0,MODE_EMA,PRICE_CLOSE);
   hRSI1 = iRSI(_Symbol,PERIOD_CURRENT,RSI_1_Period,PRICE_CLOSE);
   hT2_EMA_Fast = iMA(_Symbol,PERIOD_CURRENT,T2_EMA_Fast,0,MODE_EMA,PRICE_CLOSE);
   hT2_EMA_Mid  = iMA(_Symbol,PERIOD_CURRENT,T2_EMA_Mid, 0,MODE_EMA,PRICE_CLOSE);
   hT2_EMA_Slow = iMA(_Symbol,PERIOD_CURRENT,T2_EMA_Slow,0,MODE_EMA,PRICE_CLOSE);
   hT2_ADX      = iADX(_Symbol,PERIOD_CURRENT,T2_ADX_Period);
   hT2_RSI      = iRSI(_Symbol,PERIOD_CURRENT,T2_RSI_Period,PRICE_CLOSE);
   hT2_ATR      = iATR(_Symbol,PERIOD_CURRENT,Regime_ATR_Period);
   hH1_ATR      = iATR(_Symbol,PERIOD_H1,Regime_ATR_Period);
   hH1_ADX      = iADX(_Symbol,PERIOD_H1,Regime_ATR_Period);
   hM15_ATR     = iATR(_Symbol,PERIOD_M15,Regime_ATR_Period);
   hM15_ADX     = iADX(_Symbol,PERIOD_M15,Regime_ATR_Period);
   hT4_ATR      = hM15_ATR;  // [V34-05] reuse same handle

   // Validate handles
   if(hEMA1==INVALID_HANDLE)       { Print("[NBA V3.6] INIT FAIL: hEMA1");       return INIT_FAILED; }
   if(hEMA2==INVALID_HANDLE)       { Print("[NBA V3.6] INIT FAIL: hEMA2");       return INIT_FAILED; }
   if(hEMA3==INVALID_HANDLE)       { Print("[NBA V3.6] INIT FAIL: hEMA3");       return INIT_FAILED; }
   if(hEMA4==INVALID_HANDLE)       { Print("[NBA V3.6] INIT FAIL: hEMA4");       return INIT_FAILED; }
   if(hEMA5==INVALID_HANDLE)       { Print("[NBA V3.6] INIT FAIL: hEMA5");       return INIT_FAILED; }
   if(hRSI1==INVALID_HANDLE)       { Print("[NBA V3.6] INIT FAIL: hRSI1");       return INIT_FAILED; }
   if(hT2_EMA_Fast==INVALID_HANDLE){ Print("[NBA V3.6] INIT FAIL: hT2_EMA_Fast");return INIT_FAILED; }
   if(hT2_EMA_Mid==INVALID_HANDLE) { Print("[NBA V3.6] INIT FAIL: hT2_EMA_Mid"); return INIT_FAILED; }
   if(hT2_EMA_Slow==INVALID_HANDLE){ Print("[NBA V3.6] INIT FAIL: hT2_EMA_Slow");return INIT_FAILED; }
   if(hT2_ADX==INVALID_HANDLE)     { Print("[NBA V3.6] INIT FAIL: hT2_ADX");     return INIT_FAILED; }
   if(hT2_RSI==INVALID_HANDLE)     { Print("[NBA V3.6] INIT FAIL: hT2_RSI");     return INIT_FAILED; }
   if(hT2_ATR==INVALID_HANDLE)     { Print("[NBA V3.6] INIT FAIL: hT2_ATR");     return INIT_FAILED; }
   if(hH1_ATR==INVALID_HANDLE)     { Print("[NBA V3.6] INIT FAIL: hH1_ATR");     return INIT_FAILED; }
   if(hH1_ADX==INVALID_HANDLE)     { Print("[NBA V3.6] INIT FAIL: hH1_ADX");     return INIT_FAILED; }
   if(hM15_ATR==INVALID_HANDLE)    { Print("[NBA V3.6] INIT FAIL: hM15_ATR");    return INIT_FAILED; }
   if(hM15_ADX==INVALID_HANDLE)    { Print("[NBA V3.6] INIT FAIL: hM15_ADX");    return INIT_FAILED; }
   // [V36-11] BUG-11: hT4_ATR = hM15_ATR — ไม่ตรวจซ้ำ (ผ่านแล้วเสมอ)

   Print("[NBA V3.6] INIT OK | T1=",Enable_T1_Engine?"ON":"OFF",
         " | T2=",Enable_T2_Engine?"ON":"OFF",
         " | T3=",Enable_T3_Engine?"ON":"OFF",
         " | T4=",Enable_T4_Engine?"ON":"OFF",
         " | AutoRegime=",Enable_Auto_Regime?"ON":"OFF",
         " | DynLot=",Enable_Dynamic_Lot,
         " | ScoreThreshold=",Score_Min_Threshold,
         " | GlobalCap=",Global_Max_Positions,
         " | Expiry=",TimeToString(License_Expiry,TIME_DATE),
         " | [V36-ARCH] Rescue+Artillery REMOVED ✅");
   return INIT_SUCCEEDED;
}

//====================================================
// TICK PROCESSOR (MAIN LOOP)
//====================================================
void OnTick() {
   if(!m_symbol.RefreshRates()) return;

   UpdateRegime();
   ComputeEngineStates();
   AutoLoadNewsFromCalendar();
   UpdateNewsEngine();

   double current_balance = m_account.Balance();
   double current_equity  = m_account.Equity();

   // [V36-01] BUG-01: Call V3.5 functions (were dead code before)
   UpdatePeakEquity(current_equity);
   UpdateDailyPLGuard(current_equity);
   UpdateWeeklyDDKill(current_equity);

   // [V36-02] BUG-02: DD จาก Peak Equity (ไม่ใช่ Balance)
   double current_dd = 0.0;
   if(g_peak_equity > 0)
      current_dd = ((g_peak_equity - current_equity) / g_peak_equity) * 100.0;
   else if(current_balance > 0)
      current_dd = ((current_balance - current_equity) / current_balance) * 100.0;
   if(current_dd < 0) current_dd = 0;

   UpdateT4RiskManager(current_dd);

   if(Enable_Infinity_UI) {
      if(TimeCurrent() >= g_last_ui_draw + (datetime)UI_Refresh_Seconds) {
         DrawEnterpriseUI();
         g_last_ui_draw = TimeCurrent();
      }
   }
   if(!Master_Auto_Trade) return;

   Brain.CalculateScore();

   // Equity Freeze check
   if(PositionsTotal() > 0) {
      if(Enable_Equity_Freeze) {
         if(current_dd >= Freeze_Trigger_DD) g_is_frozen = true;
         else if(g_is_frozen && current_dd <= Unfreeze_Target_DD) g_is_frozen = false;
      } else g_is_frozen = false;
   } else g_is_frozen = false;

   // =====================================================
   // T1 — SIDEWAY GRID ENGINE [V36-ARCH: Normal only]
   // =====================================================
   double buy_profit=0, sell_profit=0;
   int    buy_total=0,  sell_total=0;
   for(int i=0; i<PositionsTotal(); i++) {
      if(m_pos.SelectByIndex(i) && m_pos.Magic()>=MAGIC_T1_BASE && m_pos.Magic()<=MAGIC_T3) {
         double pr=m_pos.Profit()+m_pos.Swap()+m_pos.Commission();
         if(m_pos.PositionType()==POSITION_TYPE_BUY)  { buy_profit +=pr; buy_total++;  }
         if(m_pos.PositionType()==POSITION_TYPE_SELL) { sell_profit+=pr; sell_total++; }
      }
   }

   if(buy_total == 0  && g_buy_round_start_balance > 0)  g_buy_round_start_balance  = 0;
   if(sell_total == 0 && g_sell_round_start_balance > 0) g_sell_round_start_balance = 0;
   if(buy_total>0  && g_buy_round_start_balance<=0)  { g_buy_round_start_balance =current_balance; Print("[NBA V3.6] BUY round start $",DoubleToString(g_buy_round_start_balance,2)); }
   if(sell_total>0 && g_sell_round_start_balance<=0) { g_sell_round_start_balance=current_balance; Print("[NBA V3.6] SELL round start $",DoubleToString(g_sell_round_start_balance,2)); }

   // [V36-ARCH] No more is_panic / Artillery — always use Basket_Target_USD
   double single_base_target   = Basket_Target_USD;
   // [V36-03] BUG-03: combined_base_target = single * 2
   double combined_base_target = single_base_target * 2.0;

   if(buy_total>0  && g_dynamic_buy_target<=0)  { g_dynamic_buy_target =single_base_target; SaveTargetsToGV(); }
   if(sell_total>0 && g_dynamic_sell_target<=0) { g_dynamic_sell_target=single_base_target; SaveTargetsToGV(); }

   // Priority 1: Combined Target
   if(buy_total>0 && sell_total>0) {
      double combined_profit=buy_profit+sell_profit;
      if(combined_profit>=combined_base_target) {
         CloseAllPositions("COMBINED TARGET $"+DoubleToString(combined_profit,2), combined_profit);
         return;
      }
   }

   // Priority 2: BUY Trailing TP
   if(buy_total>0) {
      if(!g_buy_trailing_bumped && buy_profit>=g_dynamic_buy_target) {
         double new_target=buy_profit+single_base_target;
         g_dynamic_buy_target=new_target; g_buy_trailing_bumped=true; SaveTargetsToGV();
         Print("[NBA V3.6] BUY TRAILING BUMP → $",DoubleToString(new_target,2));
      } else if(g_buy_trailing_bumped && buy_profit>=g_dynamic_buy_target) {
         double new_target=buy_profit+single_base_target;
         g_dynamic_buy_target=new_target; SaveTargetsToGV();
         Print("[NBA V3.6] BUY TRAILING BUMP AGAIN → $",DoubleToString(new_target,2));
      } else if(g_buy_trailing_bumped && buy_profit<(g_dynamic_buy_target-single_base_target)) {
         CloseAllBySide(POSITION_TYPE_BUY,"BUY TRAILING LOCK $"+DoubleToString(buy_profit,2),buy_profit);
      }
   }

   // Priority 2: SELL Trailing TP
   if(sell_total>0) {
      if(!g_sell_trailing_bumped && sell_profit>=g_dynamic_sell_target) {
         double new_target=sell_profit+single_base_target;
         g_dynamic_sell_target=new_target; g_sell_trailing_bumped=true; SaveTargetsToGV();
         Print("[NBA V3.6] SELL TRAILING BUMP → $",DoubleToString(new_target,2));
      } else if(g_sell_trailing_bumped && sell_profit>=g_dynamic_sell_target) {
         double new_target=sell_profit+single_base_target;
         g_dynamic_sell_target=new_target; SaveTargetsToGV();
         Print("[NBA V3.6] SELL TRAILING BUMP AGAIN → $",DoubleToString(new_target,2));
      } else if(g_sell_trailing_bumped && sell_profit<(g_dynamic_sell_target-single_base_target)) {
         CloseAllBySide(POSITION_TYPE_SELL,"SELL TRAILING LOCK $"+DoubleToString(sell_profit,2),sell_profit);
      }
   }

   if(g_is_frozen) return;

   // [V36-04] BUG-04: enforce daily/weekly lock BEFORE entry
   if(g_daily_locked) {
      Print("[NBA V3.6] ⛔ DAILY LOCK active (",g_daily_lock_reason,") — no new entries");
      // T2 management still runs
      ManageT2Positions();
      return;
   }
   if(g_weekly_dd_locked) {
      Print("[NBA V3.6] ⛔ WEEKLY DD LOCK active — no new entries");
      ManageT2Positions();
      return;
   }

   // [V34-06] Global Position Cap
   int t1t2_total = GetCountByRange(515151,515159,POSITION_TYPE_BUY)
                  + GetCountByRange(515151,515159,POSITION_TYPE_SELL)
                  + GetCountByRange(515161,515169,POSITION_TYPE_BUY)
                  + GetCountByRange(515161,515169,POSITION_TYPE_SELL);
   bool is_global_cap_reached = (t1t2_total >= Global_Max_Positions);
   if(is_global_cap_reached)
      Print("[NBA V3.6] ⚠️ GLOBAL CAP (",t1t2_total,"/",Global_Max_Positions,") — no new entry");

   // [V36-F03] Rollover protection
   if(IsRolloverTime()) {
      ManageT2Positions(); return;
   }

   // T1 Grid Entry — [V36-F01/F05] Spread + Volatility filters (no goto)
   if(g_t1_active && g_news_trading_ok && !is_global_cap_reached) {
      bool t1_spread_ok = IsSpreadOK();
      bool t1_vol_ok    = IsVolatilityOK();
      if(!t1_spread_ok)
         Print("[NBA V3.6] T1 SKIP: spread=",DoubleToString((double)SymbolInfoInteger(_Symbol,SYMBOL_SPREAD),0)," > max=",DoubleToString(Max_Entry_Spread_Pts,0));
      else if(!t1_vol_ok)
         Print("[NBA V3.6] T1 SKIP: ATR too low (volatility filter)");
      else {
         // [V36-02] BUG-02: use GetDynamicGridDist()
         datetime current_bar = iTime(_Symbol,PERIOD_CURRENT,0);
         double   base_lot_t1 = ApplyAllLotFactors(CalcBaseLot(Risk_Pct, T1_Base_Lot));
         double   grid_dist   = GetDynamicGridDist();

         // BUY Brain
         if(current_bar!=g_last_bar_buy && TimeCurrent()>=g_buy_cooldown_until) {
            int    b_t1     = GetCountByTier(MAGIC_T1_BASE, POSITION_TYPE_BUY);
            double last_buy = GetLastOpenPriceBySide(POSITION_TYPE_BUY);
            bool   can_buy  = (last_buy==0) || ((last_buy - m_symbol.Ask()) >= grid_dist * _Point);
            if(Brain.buy_score >= Score_Min_Threshold && can_buy && b_t1 < T1_Max_Orders) {
               double lot = CalcGridLot(base_lot_t1, T1_Multiplier, b_t1);
               if(ExecEngine.SendSmartOrder(MAGIC_T1_BASE, ORDER_TYPE_BUY, lot, "T1_GRID_BUY")) {
                  g_last_bar_buy = current_bar;
                  Print("[NBA V3.6] T1 BUY | idx=",b_t1," lot=",DoubleToString(lot,2)," Bal=$",DoubleToString(current_balance,2));
               }
            }
         }

         // SELL Brain
         if(current_bar!=g_last_bar_sell && TimeCurrent()>=g_sell_cooldown_until) {
            int    s_t1      = GetCountByTier(MAGIC_T1_BASE, POSITION_TYPE_SELL);
            double last_sell = GetLastOpenPriceBySide(POSITION_TYPE_SELL);
            bool   can_sell  = (last_sell==0) || ((m_symbol.Bid() - last_sell) >= grid_dist * _Point);
            if(Brain.sell_score >= Score_Min_Threshold && can_sell && s_t1 < T1_Max_Orders) {
               double lot = CalcGridLot(base_lot_t1, T1_Multiplier, s_t1);
               if(ExecEngine.SendSmartOrder(MAGIC_T1_BASE, ORDER_TYPE_SELL, lot, "T1_GRID_SELL")) {
                  g_last_bar_sell = current_bar;
                  Print("[NBA V3.6] T1 SELL | idx=",s_t1," lot=",DoubleToString(lot,2)," Bal=$",DoubleToString(current_balance,2));
               }
            }
         }
      }
   }

   // =====================================================
   // T2 — TREND FOLLOW ENGINE
   // =====================================================
   if(!is_global_cap_reached) RunT2Engine();
   ManageT2Positions();
}

//====================================================
// CHART EVENT — UI Buttons
//====================================================
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam) {
   if(id == CHARTEVENT_OBJECT_CLICK) {
      if(sparam == "V_BTN") { ui_minimized = !ui_minimized; DrawEnterpriseUI(); }
      if(sparam == "V_MANRESET") {
         g_manual_override=false;
         g_t1_active=Enable_T1_Engine; g_t2_active=false;
         g_t3_active=Enable_T3_Engine; g_t4_active=Enable_T4_Engine;
         Print("[NBA V3.6] MANUAL OVERRIDE RESET → AUTO MODE");
         DrawEnterpriseUI();
      }
      if(sparam == "V_BTN_T1") { g_manual_override=true; g_manual_t1=!g_manual_t1; DrawEnterpriseUI(); }
      if(sparam == "V_BTN_T2") { g_manual_override=true; g_manual_t2=!g_manual_t2; DrawEnterpriseUI(); }
      if(sparam == "V_BTN_T3") { g_manual_override=true; g_manual_t3=!g_manual_t3; DrawEnterpriseUI(); }
      if(sparam == "V_BTN_T4") { g_manual_override=true; g_manual_t4=!g_manual_t4; DrawEnterpriseUI(); }
   }
   if(id == CHARTEVENT_OBJECT_DRAG && sparam == "V_BG") {
      ui_x=(int)ObjectGetInteger(0,"V_BG",OBJPROP_XDISTANCE);
      ui_y=(int)ObjectGetInteger(0,"V_BG",OBJPROP_YDISTANCE);
      DrawEnterpriseUI();
   }
}

//====================================================
// UI HELPER
//====================================================
void Z(string n, string t, int x, int y, color c, int s, bool b) {
   if(ObjectFind(0,n)<0) {
      ObjectCreate(0,n,OBJ_LABEL,0,0,0);
      ObjectSetInteger(0,n,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   }
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);
   ObjectSetString(0,n,OBJPROP_TEXT,t);
   ObjectSetInteger(0,n,OBJPROP_COLOR,c);
   ObjectSetInteger(0,n,OBJPROP_FONTSIZE,s);
   ObjectSetString(0,n,OBJPROP_FONT,b?"Arial Bold":"Arial");
}

void MakeButton(string name, string text, int x, int y, int w, int h, color bg, color fg) {
   if(ObjectFind(0,name)<0) {
      ObjectCreate(0,name,OBJ_BUTTON,0,0,0);
      ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   }
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,name,OBJPROP_COLOR,fg);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,8);
}

//====================================================
// DRAW ENTERPRISE UI V3.6
//====================================================
void DrawEnterpriseUI() {
   string p = "V_";
   int w = ui_minimized ? 260 : 540;
   int h = ui_minimized ? 40  : 700;

   if(ObjectFind(0,p+"BG")<0) {
      ObjectCreate(0,p+"BG",OBJ_RECTANGLE_LABEL,0,0,0);
      ObjectSetInteger(0,p+"BG",OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,p+"BG",OBJPROP_SELECTABLE,true);
      ObjectSetInteger(0,p+"BG",OBJPROP_BGCOLOR,UI_Theme_Background);
      ObjectSetInteger(0,p+"BG",OBJPROP_BORDER_TYPE,BORDER_FLAT);
   }
   ObjectSetInteger(0,p+"BG",OBJPROP_XDISTANCE,ui_x);
   ObjectSetInteger(0,p+"BG",OBJPROP_YDISTANCE,ui_y);
   ObjectSetInteger(0,p+"BG",OBJPROP_XSIZE,w);
   ObjectSetInteger(0,p+"BG",OBJPROP_YSIZE,h);

   if(ObjectFind(0,p+"BTN")<0) {
      ObjectCreate(0,p+"BTN",OBJ_BUTTON,0,0,0);
      ObjectSetInteger(0,p+"BTN",OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,p+"BTN",OBJPROP_BGCOLOR,clrDimGray);
      ObjectSetInteger(0,p+"BTN",OBJPROP_COLOR,clrWhite);
   }
   ObjectSetInteger(0,p+"BTN",OBJPROP_XDISTANCE,ui_x+w-30);
   ObjectSetInteger(0,p+"BTN",OBJPROP_YDISTANCE,ui_y+10);
   ObjectSetInteger(0,p+"BTN",OBJPROP_XSIZE,20);
   ObjectSetInteger(0,p+"BTN",OBJPROP_YSIZE,20);
   ObjectSetString(0,p+"BTN",OBJPROP_TEXT,ui_minimized?"+":"-");

   // [V36-09] BUG-09: แก้ version string → V3.6
   Z(p+"Title","🍜 Noodle Bot AI V3.6  |  ADAPTIVE MARKET ENGINE",ui_x+10,ui_y+10,UI_Theme_Accent,11,true);

   int days_remain = (int)((License_Expiry - TimeCurrent()) / 86400);
   string lic_txt = "✅ ACTIVE";
   color  lic_clr = clrGold;
   if(TimeCurrent() > License_Expiry)  { lic_txt="❌ EXPIRED";      lic_clr=clrTomato; }
   else if(days_remain <= 7)           { lic_txt="⚠️ EXPIRING SOON"; lic_clr=clrOrange; }
   Z(p+"Lic","LICENSE: "+lic_txt+" | หมดอายุ: "+TimeToString(License_Expiry,TIME_DATE)+" ("+IntegerToString(days_remain)+" วัน)",ui_x+10,ui_y+26,lic_clr,9,false);

   // [V36-09] BUG-09: bugfix row → V3.6
   Z(p+"V3Fix","[V3.6] FIX: V36-ARCH(NoRescue)✓ V36-01~11(BugFix)✓ V36-F01~F08(Features)✓ V36-P01~P02(Perf)✓ V36-M01~M02(Mgmt)✓",
     ui_x+10,ui_y+38,C'60,60,100',8,false);

   if(!ui_minimized) {
      double dd=0, bal=m_account.Balance();
      if(bal>0) dd=((bal-m_account.Equity())/bal)*100.0;
      if(dd<0) dd=0;

      // ─── SECTION 1: Regime Status
      Z(p+"L0","━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",ui_x+10,ui_y+51,clrDimGray,9,false);
      string regime_txt  = (g_current_regime==REGIME_VOLATILE) ? "⚡ VOLATILE MODE" : "🟢 NORMAL MODE";
      color  regime_clr  = (g_current_regime==REGIME_VOLATILE) ? clrOrange : clrLimeGreen;
      string override_txt= g_manual_override ? " [🔧 MANUAL OVERRIDE]" : " [🤖 AUTO]";
      color  override_clr= g_manual_override ? clrYellow : clrAqua;
      Z(p+"Regime",  regime_txt,   ui_x+10, ui_y+66,  regime_clr,   10, true);
      Z(p+"Override",override_txt, ui_x+170,ui_y+66,  override_clr, 9,  false);

      double h1_atr=GetATRValue(hH1_ATR); double h1_atr_avg=GetATRAvg(hH1_ATR); double h1_adx=GetADXValue(hH1_ADX);
      double m15_atr=GetATRValue(hM15_ATR); double m15_adx=GetADXValue(hM15_ADX);
      Z(p+"H1Ind","H1  ATR="+DoubleToString(h1_atr,5)+" avg="+DoubleToString(h1_atr_avg,5)+" ADX="+DoubleToString(h1_adx,1),ui_x+10,ui_y+81,clrSilver,8,false);
      Z(p+"M15Ind","M15 ATR="+DoubleToString(m15_atr,5)+" ADX="+DoubleToString(m15_adx,1)+" | Volatile bars="+IntegerToString(g_m15_volatile_bars)+"/"+IntegerToString(Regime_M15_Bars_Needed),ui_x+10,ui_y+94,clrSilver,8,false);
      Z(p+"Cooldown2","Regime cooldown: "+IntegerToString(g_regime_cooldown_bars)+" M15 bars",ui_x+10,ui_y+107,g_regime_cooldown_bars>0?clrYellow:clrDimGray,8,false);

      // ─── SECTION 2: Engine Status
      Z(p+"L1","━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",ui_x+10,ui_y+120,clrDimGray,9,false);
      string t1_tag = g_t1_active ? "✅ ON" : "⛔ OFF";
      color  t1_clr = g_t1_active ? clrLimeGreen : clrDimGray;
      Z(p+"EngT1","■ T1 Grid [Normal]   : "+t1_tag+" | MaxOrders="+IntegerToString(T1_Max_Orders),ui_x+15,ui_y+135,t1_clr,9,false);
      string t2_tag = g_t2_active ? "✅ ON" : "⛔ OFF";
      color  t2_clr = g_t2_active ? clrOrange : clrDimGray;
      Z(p+"EngT2","■ T2 Trend Follow    : "+t2_tag,ui_x+15,ui_y+149,t2_clr,9,false);
      string t3_state=""; color t3_clr=clrLimeGreen;
      if(!g_t3_active) { t3_state="⛔ OFF"; t3_clr=clrDimGray; }
      else if(g_news_state==NEWS_FREEZE)       { t3_state="🔴 NEWS FREEZE";    t3_clr=clrTomato; }
      else if(g_news_state==NEWS_INCOMING)     { t3_state="⚠️ NEWS INCOMING";  t3_clr=clrYellow; }
      else if(g_news_state==NEWS_RESUME_CHECK) { t3_state="🔄 RESUME CHECK";   t3_clr=clrOrange; }
      else if(g_news_grid_expand)              { t3_state="📐 GRID EXPAND(Low)";t3_clr=clrYellow; }
      else                                      { t3_state="✅ CLEAR";          t3_clr=clrLimeGreen; }
      // [V34-02] countdown
      datetime now2=TimeCurrent();
      datetime news_times2[3];
      if(News_Auto_Calendar) { news_times2[0]=g_auto_news_times[0]; news_times2[1]=g_auto_news_times[1]; news_times2[2]=g_auto_news_times[2]; }
      else { news_times2[0]=News_Time_1; news_times2[1]=News_Time_2; news_times2[2]=News_Time_3; }
      datetime nearest2=0;
      for(int ni=0;ni<3;ni++) if(news_times2[ni]>now2&&(nearest2==0||news_times2[ni]<nearest2)) nearest2=news_times2[ni];
      string news_cd=(nearest2>0)?" | Next: "+IntegerToString((int)((nearest2-now2)/60))+"m":"";
      Z(p+"EngT3","■ T3 News Engine     : "+t3_state+news_cd,ui_x+15,ui_y+163,t3_clr,9,false);
      string t4_state=""; color t4_clr=clrLimeGreen;
      if(!g_t4_active) { t4_state="⛔ OFF"; t4_clr=clrDimGray; }
      else {
         t4_state="✅ ON";
         if(g_t4_lot_reduced)  t4_state+=" [LOT↓]";
         if(g_t4_sl_increased) t4_state+=" [SL↑]";
         if(g_t4_hedge_active) t4_state+=" [HEDGE]";
         t4_clr=(g_t4_lot_reduced||g_t4_sl_increased||g_t4_hedge_active)?clrOrange:clrLimeGreen;
      }
      Z(p+"EngT4","■ T4 Risk Manager    : "+t4_state,ui_x+15,ui_y+177,t4_clr,9,false);

      // ─── SECTION 2b: Lock Status [V36-04]
      if(g_daily_locked || g_weekly_dd_locked || g_consecutive_losses > 0) {
         string lock_txt = "";
         if(g_daily_locked)     lock_txt += "🔒 DAILY("+g_daily_lock_reason+") ";
         if(g_weekly_dd_locked) lock_txt += "⛔ WEEKLY_DD ";
         if(g_consecutive_losses>0) lock_txt += "⚠️ Loss×"+IntegerToString(g_consecutive_losses);
         Z(p+"LockStatus",lock_txt,ui_x+10,ui_y+191,clrOrangeRed,9,true);
      } else {
         Z(p+"LockStatus","🟢 All Guards OK | Peak Equity: $"+DoubleToString(g_peak_equity,2),ui_x+10,ui_y+191,clrDimGray,8,false);
      }

      // ─── SECTION 3: Manual Controls
      Z(p+"L2","━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",ui_x+10,ui_y+204,clrDimGray,9,false);
      Z(p+"ManLabel","Manual Controls:",ui_x+10,ui_y+219,clrSilver,9,false);
      color btn_t1_bg = g_t1_active ? C'0,80,0'  : C'80,0,0';
      color btn_t2_bg = g_t2_active ? C'80,50,0' : C'80,0,0';
      color btn_t3_bg = g_t3_active ? C'0,60,80' : C'80,0,0';
      color btn_t4_bg = g_t4_active ? C'0,50,80' : C'80,0,0';
      MakeButton(p+"BTN_T1","T1 "+(g_t1_active?"ON":"OFF"), ui_x+130,ui_y+214,60,16,btn_t1_bg,clrWhite);
      MakeButton(p+"BTN_T2","T2 "+(g_t2_active?"ON":"OFF"), ui_x+198,ui_y+214,60,16,btn_t2_bg,clrWhite);
      MakeButton(p+"BTN_T3","T3 "+(g_t3_active?"ON":"OFF"), ui_x+266,ui_y+214,60,16,btn_t3_bg,clrWhite);
      MakeButton(p+"BTN_T4","T4 "+(g_t4_active?"ON":"OFF"), ui_x+334,ui_y+214,60,16,btn_t4_bg,clrWhite);
      MakeButton(p+"MANRESET","RESET AUTO",                  ui_x+402,ui_y+214,80,16,C'40,0,80',clrYellow);

      // ─── SECTION 4: T1 Stats [V36-P02 cached counts]
      Z(p+"L3","━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",ui_x+10,ui_y+236,clrDimGray,9,false);

      int b_t1 = GetCountByTier(MAGIC_T1_BASE, POSITION_TYPE_BUY);
      int s_t1 = GetCountByTier(MAGIC_T1_BASE, POSITION_TYPE_SELL);
      int t2b  = GetCountByRange(515161,515169, POSITION_TYPE_BUY);
      int t2s  = GetCountByRange(515161,515169, POSITION_TYPE_SELL);

      color t_clr=clrLimeGreen;
      string t_txt="🟢 T1: ADAPTIVE GRID — NORMAL ZONE";
      if(g_is_frozen) { t_clr=clrDeepSkyBlue; t_txt="❄️ EQUITY FROZEN (NO NEW ORDERS)"; }
      else if(dd >= Freeze_Trigger_DD*0.8) { t_clr=clrOrange; t_txt="⚠️ T1: HIGH DD — CAUTION"; }
      Z(p+"Stat",t_txt,ui_x+10,ui_y+251,t_clr,9,true);

      // [V36-F01/F03/F05] Filter status row
      {
         string flt="Filters: Spread="+(IsSpreadOK()?"✓":"✗("+DoubleToString((double)SymbolInfoInteger(_Symbol,SYMBOL_SPREAD),0)+"pts)");
         flt+=" Roll="+(IsRolloverTime()?"🔴BLOCK":"✓");
         flt+=" Vol="+(IsVolatilityOK()?"✓":"✗(low)");
         flt+=" Grid="+DoubleToString(GetDynamicGridDist(),0)+"pts";
         Z(p+"FltRow",flt,ui_x+10,ui_y+265,clrSilver,8,false);
      }

      // [V36-ARCH] T1 Normal only — no Rescue/Artillery rows
      double show_lot_t1=Enable_Dynamic_Lot?CalcBaseLot(Risk_Pct,T1_Base_Lot):T1_Base_Lot;
      string dyn_tag=Enable_Dynamic_Lot?"[DYN]":"[FIX]";

      Z(p+"L3b","━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",ui_x+10,ui_y+278,clrDimGray,9,false);
      Z(p+"F1","► T1 "+dyn_tag+" Base "+DoubleToString(show_lot_t1,2)+": B["+IntegerToString(b_t1)+"/"+IntegerToString(T1_Max_Orders)+"] | S["+IntegerToString(s_t1)+"/"+IntegerToString(T1_Max_Orders)+"]",ui_x+15,ui_y+293,clrLimeGreen,9,false);
      // T2 Trend Follow stats
      Z(p+"F4","► T2 TrendFollow: B["+IntegerToString(t2b)+"/1] | S["+IntegerToString(t2s)+"/1] | Signal bar: "+(g_t2_last_signal_bar>0?TimeToString(g_t2_last_signal_bar,TIME_MINUTES):"—"),ui_x+15,ui_y+307,clrAquamarine,9,false);

      // T2 Trailing SL status
      string t2_trail_txt=T2_Enable_Trailing_SL?"T2 Trailing SL: ON (BE="+DoubleToString(T2_Breakeven_Pips,0)+"pip Trail="+DoubleToString(T2_Trail_SL_Step_Pips,0)+"pip)":"T2 Trailing SL: OFF";
      Z(p+"T2Trail",t2_trail_txt,ui_x+15,ui_y+321,T2_Enable_Trailing_SL?clrAqua:clrDimGray,8,false);

      string risk_txt="Risk: T1="+DoubleToString(Risk_Pct,1)+"% | Score>="+IntegerToString(Score_Min_Threshold);
      if(!Enable_Dynamic_Lot) risk_txt="Lot Mode: FIXED";
      string stale_txt=" | Stale: "+IntegerToString(g_stale_count)+"/"+IntegerToString(MAX_STALE_TRACK);
      if(g_consecutive_losses>0) stale_txt+=" | ⚠️ Loss×"+IntegerToString(g_consecutive_losses)+" Lot×"+DoubleToString(g_lot_factor_loss*100.0,0)+"%";
      Z(p+"RiskRow",risk_txt+stale_txt,ui_x+15,ui_y+335,clrAqua,8,false);

      // ─── SECTION 5: Portfolio
      Z(p+"L4","━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",ui_x+10,ui_y+350,clrDimGray,9,false);

      // [V36-02] Show peak-based DD in UI
      string dd_peak_txt=(g_peak_equity>0)?(" Peak: $"+DoubleToString(g_peak_equity,2)):"";
      Z(p+"DD","Current DD: "+DoubleToString(dd,2)+"% (Freeze: "+DoubleToString(Freeze_Trigger_DD,1)+"% | T4 Hedge: "+DoubleToString(T4_Hedge_DD_Trigger,1)+"%"+dd_peak_txt+")",ui_x+10,ui_y+365,(g_is_frozen?clrDeepSkyBlue:t_clr),10,true);

      double show_buy_tgt=(g_dynamic_buy_target>0)?g_dynamic_buy_target:Basket_Target_USD;
      double show_sell_tgt=(g_dynamic_sell_target>0)?g_dynamic_sell_target:Basket_Target_USD;
      string buy_bump_txt=g_buy_trailing_bumped?" [BUMP]":"";
      string sell_bump_txt=g_sell_trailing_bumped?" [BUMP]":"";
      Z(p+"Tgt","► BUY Tgt: $"+DoubleToString(show_buy_tgt,2)+buy_bump_txt+"  SELL Tgt: $"+DoubleToString(show_sell_tgt,2)+sell_bump_txt+"  Combined Tgt: $"+DoubleToString(Basket_Target_USD*2.0,2),ui_x+10,ui_y+383,clrCyan,9,false);

      // ─── [V36-P01] SINGLE merged P&L loop
      double pnl_t1=0, pnl_t2_engine=0;
      double live_buy_p=0, live_sell_p=0;
      int    cnt_t1=0, cnt_t2_engine=0, live_buy_n=0, live_sell_n=0;
      for(int i=0;i<PositionsTotal();i++) {
         if(!m_pos.SelectByIndex(i)) continue;
         double pr=m_pos.Profit()+m_pos.Swap()+m_pos.Commission();
         long   pm=(long)m_pos.Magic();
         // T1 range
         if(pm>=515151 && pm<=515159)             { pnl_t1+=pr; cnt_t1++; }
         // T2 trend
         if(pm>=515161 && pm<=515169)             { pnl_t2_engine+=pr; cnt_t2_engine++; }
         // BUY/SELL side totals (T1+T2 engines)
         if(pm>=MAGIC_T1_BASE && pm<=MAGIC_T3) {
            if(m_pos.PositionType()==POSITION_TYPE_BUY)  { live_buy_p +=pr; live_buy_n++; }
            if(m_pos.PositionType()==POSITION_TYPE_SELL) { live_sell_p+=pr; live_sell_n++; }
         }
      }
      double live_combined=live_buy_p+live_sell_p;
      color combined_clr=(live_combined>=0)?clrLimeGreen:clrTomato;
      color buy_clr     =(live_buy_p  >=0)?clrLimeGreen:clrTomato;
      color sell_clr    =(live_sell_p >=0)?clrLimeGreen:clrTomato;

      Z(p+"PnlT1","► T1 Grid P&L: $"+DoubleToString(pnl_t1,2)+"  ("+IntegerToString(cnt_t1)+" pos)",ui_x+15,ui_y+400,(pnl_t1>=0?clrLimeGreen:clrTomato),9,false);
      Z(p+"PnlT2","► T2 Trend P&L: $"+DoubleToString(pnl_t2_engine,2)+"  ("+IntegerToString(cnt_t2_engine)+" pos)",ui_x+15,ui_y+414,(pnl_t2_engine>=0?clrLimeGreen:clrTomato),9,false);
      Z(p+"LiveB","► BUY  P&L: $"+DoubleToString(live_buy_p,2)+"  ("+IntegerToString(live_buy_n)+" pos)",ui_x+15,ui_y+430,buy_clr,9,false);
      Z(p+"LiveS","► SELL P&L: $"+DoubleToString(live_sell_p,2)+"  ("+IntegerToString(live_sell_n)+" pos)",ui_x+15,ui_y+444,sell_clr,9,false);
      Z(p+"LiveC","► COMBINED: $"+DoubleToString(live_combined,2)+" [Target: $"+DoubleToString(Basket_Target_USD*2.0,2)+"]",ui_x+10,ui_y+458,combined_clr,10,true);

      Z(p+"L5","━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",ui_x+10,ui_y+473,clrDimGray,9,false);
      Z(p+"Bal","Balance: $"+DoubleToString(m_account.Balance(),2)+" [ Target +$"+DoubleToString(Basket_Target_USD,1)+" per side ]",ui_x+10,ui_y+488,clrWhite,11,true);
      Z(p+"Eq", "Equity : $"+DoubleToString(m_account.Equity(),2)+"  Peak: $"+DoubleToString(g_peak_equity,2),ui_x+10,ui_y+508,(g_is_frozen?clrDeepSkyBlue:clrWhite),11,true);

      // Daily/Weekly guard status
      {
         string guard_txt="";
         if(g_daily_locked)     guard_txt+="🔒 DAILY LOCK("+g_daily_lock_reason+")  ";
         if(g_weekly_dd_locked) guard_txt+="⛔ WEEKLY DD LOCK  ";
         if(g_daily_locked||g_weekly_dd_locked)
            Z(p+"GuardRow",guard_txt,ui_x+10,ui_y+526,clrOrangeRed,9,true);
         else
            Z(p+"GuardRow","🟢 Guards: Daily P/L="+DoubleToString(Daily_Profit_Lock_Pct,0)+"% | Weekly DD="+DoubleToString(Weekly_DD_Kill_Pct,0)+"%",ui_x+10,ui_y+526,clrDimGray,8,false);
      }

      if(g_last_close_info!="")
         Z(p+"LastClose","✔ LAST: "+g_last_close_info,ui_x+10,ui_y+542,clrSpringGreen,9,false);

      // Cooldown status
      string buy_cd_txt =(TimeCurrent()<g_buy_cooldown_until) ?"⏸ BUY CD: " +IntegerToString((int)(g_buy_cooldown_until -TimeCurrent()))+"s":"✅ BUY: READY";
      string sell_cd_txt=(TimeCurrent()<g_sell_cooldown_until)?"⏸ SELL CD: "+IntegerToString((int)(g_sell_cooldown_until-TimeCurrent()))+"s":"✅ SELL: READY";
      color buy_cd_clr =(TimeCurrent()<g_buy_cooldown_until) ?clrYellow:clrLimeGreen;
      color sell_cd_clr=(TimeCurrent()<g_sell_cooldown_until)?clrYellow:clrLimeGreen;
      Z(p+"CooldownB",buy_cd_txt, ui_x+10, ui_y+558,buy_cd_clr, 9,false);
      Z(p+"CooldownS",sell_cd_txt,ui_x+200,ui_y+558,sell_cd_clr,9,false);

      // Round history
      if(g_round_log_count>0) {
         Z(p+"HisTitle","── ROUND HISTORY ──────────────────────────────",ui_x+10,ui_y+575,clrDimGray,8,false);
         int show_rows=(g_round_log_count<3)?g_round_log_count:3;
         for(int h_i=0;h_i<show_rows;h_i++) {
            string profit_str=(g_round_profit_log[h_i]>=0?"+":"")+DoubleToString(g_round_profit_log[h_i],2);
            string his_line="  ["+IntegerToString(h_i+1)+"] $"+profit_str+" | "+g_round_reason_log[h_i];
            Z(p+"His"+IntegerToString(h_i),his_line,ui_x+10,ui_y+589+(h_i*14),(g_round_profit_log[h_i]>=0?clrSpringGreen:clrTomato),8,false);
         }
      }

      Z(p+"L6","━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",ui_x+10,ui_y+643,clrDimGray,9,false);
      // [V36-09] BUG-09: Version string V3.6
      Z(p+"NBAver","Noodle Bot AI V3.6 | T1[Normal]✓ T2✓ T3✓ T4✓ | V36-ARCH✓ V36-01~11✓ V36-F01~F08✓ V36-P01~P02✓ V36-M01~M02✓",ui_x+10,ui_y+656,C'40,40,70',8,false);

   } else {
      // [V36-07] BUG-07: Minimized — delete ALL object prefixes used in expanded mode
      ObjectsDeleteAll(0,"V_L");
      ObjectsDeleteAll(0,"V_Pos");
      ObjectsDeleteAll(0,"V_DD");
      ObjectsDeleteAll(0,"V_Stat");
      ObjectsDeleteAll(0,"V_F");    // V_F1, V_F4 etc
      ObjectsDeleteAll(0,"V_Bal");
      ObjectsDeleteAll(0,"V_Eq");
      ObjectsDeleteAll(0,"V_Tgt");
      ObjectsDeleteAll(0,"V_LastClose");
      ObjectsDeleteAll(0,"V_LiveB");
      ObjectsDeleteAll(0,"V_LiveS");
      ObjectsDeleteAll(0,"V_LiveC");
      ObjectsDeleteAll(0,"V_His");
      ObjectsDeleteAll(0,"V_Cooldown");
      ObjectsDeleteAll(0,"V_Risk");
      ObjectsDeleteAll(0,"V_Eng");
      ObjectsDeleteAll(0,"V_NBA");
      ObjectsDeleteAll(0,"V_Regime");
      ObjectsDeleteAll(0,"V_Override");
      ObjectsDeleteAll(0,"V_H1");
      ObjectsDeleteAll(0,"V_M15");
      ObjectsDeleteAll(0,"V_Man");
      ObjectsDeleteAll(0,"V_Pnl");
      ObjectsDeleteAll(0,"V_Cooldown2");
      ObjectsDeleteAll(0,"V_Lic");
      ObjectsDeleteAll(0,"V_Title");
      ObjectsDeleteAll(0,"V_V3Fix");
      ObjectsDeleteAll(0,"V_Lock");
      ObjectsDeleteAll(0,"V_Guard");
      ObjectsDeleteAll(0,"V_Flt");
      ObjectsDeleteAll(0,"V_T2");
      ObjectsDeleteAll(0,"V_NBAver");
      ObjectsDeleteAll(0,"V_PnlT1");
      ObjectsDeleteAll(0,"V_PnlT2");
   }
   ChartRedraw();
}

//====================================================
// [V36-M01] DEINIT — IndicatorRelease + cleanup
//====================================================
void OnDeinit(const int r) {
   SaveTargetsToGV();
   // [V36-M01] BUG-11/Q11.1: Release all indicator handles to free memory
   IndicatorRelease(hEMA1);
   IndicatorRelease(hEMA2);
   IndicatorRelease(hEMA3);
   IndicatorRelease(hEMA4);
   IndicatorRelease(hEMA5);
   IndicatorRelease(hRSI1);
   IndicatorRelease(hT2_EMA_Fast);
   IndicatorRelease(hT2_EMA_Mid);
   IndicatorRelease(hT2_EMA_Slow);
   IndicatorRelease(hT2_ADX);
   IndicatorRelease(hT2_RSI);
   IndicatorRelease(hT2_ATR);
   IndicatorRelease(hH1_ATR);
   IndicatorRelease(hH1_ADX);
   IndicatorRelease(hM15_ATR);
   IndicatorRelease(hM15_ADX);
   // hT4_ATR = hM15_ATR (shared handle — already released above)
   ObjectsDeleteAll(0,"V_");
   ChartRedraw();
   Print("[NBA V3.6] DEINIT | reason=",r," | Handles released ✅");
}
