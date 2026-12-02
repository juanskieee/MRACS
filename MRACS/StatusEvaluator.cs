
using System;
using System.Collections.Generic;
using System.Data;

namespace MRACS.Shared
{
    public static class StatusEvaluator
    {
        // Parses ints from DataRow safely.
        public static int? GetInt(DataRow row, string col)
        {
            if (row == null || !row.Table.Columns.Contains(col))
                return null;

            var val = row[col];
            if (val == null || val == DBNull.Value)
                return null;

            int x;
            if (int.TryParse(val.ToString(), out x))
                return x;

            return null;
        }

        // Default pass rule: all units passed => pn == n
        // Set allowThresholdRatio (e.g., 0.95) to use percentage if needed.
        public static bool IsStepPass(int? pn, int? n, double allowThresholdRatio)
        {
            if (!pn.HasValue || !n.HasValue || n.Value <= 0)
                return false; // treat missing as not passable

            if (allowThresholdRatio > 0)
                return (pn.Value / (double)n.Value) >= allowThresholdRatio;

            return pn.Value == n.Value;
        }

        // Evaluates steps for each flow and returns two lists (passed, failed) of display names.
        public static void EvaluateFlowSteps(DataRow row, string flow, double thresholdRatio,
            out List<string> passed, out List<string> failed)
        {
            passed = new List<string>();
            failed = new List<string>();

            flow = (flow ?? "").ToLower();

            if (flow == "pnashi")
            {
                EvaluateStep(row, "Visual", "png_v_pn", "png_v_n", thresholdRatio, passed, failed);
                EvaluateStep(row, "X-ray", "png_xray_pn", "png_xray_n", thresholdRatio, passed, failed);
                EvaluateStep(row, "SAT",   "png_sat_pn", "png_sat_n", thresholdRatio, passed, failed);
                EvaluateStep(row, "Decap", "png_decap_pn", "png_decap_n", thresholdRatio, passed, failed);
            }
            else if (flow == "osng")
            {
                EvaluateStep(row, "Visual", "ong_v_pn", "ong_v_n", thresholdRatio, passed, failed);
                EvaluateStep(row, "X-ray",  "ong_xray_pn", "ong_xray_n", thresholdRatio, passed, failed);
                EvaluateStep(row, "SAT",    "ong_sat_pn", "ong_sat_n", thresholdRatio, passed, failed);
                EvaluateStep(row, "Decap",  "ong_decap_pn", "ong_decap_n", thresholdRatio, passed, failed);
            }
            else if (flow.StartsWith("fta"))
            {
                // fta1..fta5 -> ft_a1..ft_a5
                string suffix = flow.Substring(3); // "1".."5"
                string flow1 = "ft_a" + suffix;

                EvaluateStep(row, "Visual", flow1 + "_v_pn",     flow1 + "_v_n",     thresholdRatio, passed, failed);
                // X-ray N/A for FT flow
                EvaluateStep(row, "SAT",    flow1 + "_sat_pn",   flow1 + "_sat_n",   thresholdRatio, passed, failed);
                EvaluateStep(row, "Decap",  flow1 + "_decap_pn", flow1 + "_decap_n", thresholdRatio, passed, failed);
            }
            // else: unknown flow; leave lists empty
        }

        private static void EvaluateStep(DataRow row, string label, string pnCol, string nCol,
            double thresholdRatio, List<string> passed, List<string> failed)
        {
            int? pn = GetInt(row, pnCol);
            int? n  = GetInt(row, nCol);

            // Only evaluate when both fields exist
            if (pn.HasValue && n.HasValue)
            {
                if (IsStepPass(pn, n, thresholdRatio))
                    passed.Add(label);
                else
                    failed.Add(label);
            }
        }

        // Overall status from NG flags (for list backend).
        public static bool IsLotFailedByNgFlags(DataRow row, DataTable table, string[] ngColumns)
        {
            if (row == null || table == null || ngColumns == null) return false;

            for (int i = 0; i < ngColumns.Length; i++)
            {
                string col = ngColumns[i];
                if (!table.Columns.Contains(col)) continue;

                string val = Convert.ToString(row[col]);
                if (!string.IsNullOrEmpty(val) && string.Equals(val.Trim(), "NG", StringComparison.OrdinalIgnoreCase))
                    return true; // any NG marks failed
            }
            return false;
        }
    }
}
