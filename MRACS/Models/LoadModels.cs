using System;
using System.Collections.Generic;

namespace MRACS
{
    // Keep the original 216-column Excel template contract when new table columns are added.
    internal static class MracsExportColumns
    {
        internal const string OriginalData = @"
            D.[id], D.[status], D.[qrdata], D.[pkg], D.[device],
            D.[lotnumber], D.[dateadded], D.[proceedby], D.[qty], D.[png_actqty],
            D.[png_v_pn], D.[png_v_n], D.[png_deki_f], D.[png_xray_pn], D.[png_xray_n],
            D.[png_sat_pn], D.[png_sat_n], D.[png_decap_pn], D.[png_decap_n], D.[png_analysis_by],
            D.[png_updated_by], D.[ong_actqty], D.[ong_v_pn], D.[ong_v_n], D.[ong_deki_f],
            D.[ong_xray_pn], D.[ong_xray_n], D.[ong_sat_pn], D.[ong_sat_n], D.[ong_decap_pn],
            D.[ong_decap_n], D.[ong_analysis_by], D.[ong_updated_by], D.[ft_a1_actqty], D.[ft_a1_v_pn],
            D.[ft_a1_v_n], D.[ft_a1_deki_f], D.[ft_a1_sat_pn], D.[ft_a1_sat_n], D.[ft_a1_decap_pn],
            D.[ft_a1_decap_n], D.[ft_a1_analysis_by], D.[ft_a1_updated_by], D.[ft_a2_actqty], D.[ft_a2_v_pn],
            D.[ft_a2_v_n], D.[ft_a2_deki_f], D.[ft_a2_sat_pn], D.[ft_a2_sat_n], D.[ft_a2_decap_pn],
            D.[ft_a2_decap_n], D.[ft_a2_analysis_by], D.[ft_a2_updated_by], D.[ft_a3_actqty], D.[ft_a3_v_pn],
            D.[ft_a3_v_n], D.[ft_a3_deki_f], D.[ft_a3_sat_pn], D.[ft_a3_sat_n], D.[ft_a3_decap_pn],
            D.[ft_a3_decap_n], D.[ft_a3_analysis_by], D.[ft_a3_updated_by], D.[ft_a4_actqty], D.[ft_a4_v_pn],
            D.[ft_a4_v_n], D.[ft_a4_deki_f], D.[ft_a4_sat_pn], D.[ft_a4_sat_n], D.[ft_a4_decap_pn],
            D.[ft_a4_decap_n], D.[ft_a4_analysis_by], D.[ft_a4_updated_by], D.[ft_a5_actqty], D.[ft_a5_v_pn],
            D.[ft_a5_v_n], D.[ft_a5_deki_f], D.[ft_a5_sat_pn], D.[ft_a5_sat_n], D.[ft_a5_decap_pn],
            D.[ft_a5_decap_n], D.[ft_a5_analysis_by], D.[ft_a5_updated_by], D.[tp_act_pn], D.[tp_act_n],
            D.[tp_v_pn], D.[tp_v_n], D.[tp_deki_f], D.[tp_sat_pn], D.[tp_sat_n],
            D.[tp_analysis_by], D.[tp_updated_by], D.[tp_v_pn1], D.[tp_v_n1], D.[tp_deki_f1],
            D.[tp_analysis_by1], D.[tp_updated_by1], D.[tp_m_v_pn], D.[tp_m_v_n], D.[tp_m_deki_f],
            D.[last_update], D.[tp_act_qty], D.[tp_act_qty1], D.[tpm_updated_by], D.[lot_type],
            D.[deki_keepsampling], D.[deki_ks_qty], D.[deki_inspector], D.[deki_fb_process], D.[deki_defect],
            D.[deki_defect_details], D.[deki_remarks], D.[deki_rankmode], D.[deki_recordedby], D.[deki_time_recorded],
            D.[deki_fb], D.[deki_issued], D.[deki_trs], D.[deki_cavity], D.[deki_feedback_yn],
            D.[deki_floor], D.[deki_pn], D.[deki_n], D.[deki_process], D.[deki_defect_type],
            D.[deki_location], D.[png_xray_insp], D.[png_sat_insp], D.[png_decap_insp], D.[png_aucut],
            D.[png_shori], D.[png_wbnashi], D.[png_pnashi], D.[png_good], D.[png_defect],
            D.[ong_xray_insp], D.[ong_sat_insp], D.[ong_decap_insp], D.[ong_aucut], D.[ong_shori],
            D.[ong_wbnashi], D.[ong_pnashi], D.[ong_good], D.[ong_defect], D.[ft_a1_xray_insp],
            D.[ft_a1_sat_insp], D.[ft_a1_decap_insp], D.[ft_a1_aucut], D.[ft_a1_shori], D.[ft_a1_wbnashi],
            D.[ft_a1_pnashi], D.[ft_a1_good], D.[ft_a1_defect], D.[ft_a2_xray_insp], D.[ft_a2_sat_insp],
            D.[ft_a2_decap_insp], D.[ft_a2_aucut], D.[ft_a2_shori], D.[ft_a2_wbnashi], D.[ft_a2_pnashi],
            D.[ft_a2_good], D.[ft_a2_defect], D.[ft_a3_xray_insp], D.[ft_a3_sat_insp], D.[ft_a3_decap_insp],
            D.[ft_a3_aucut], D.[ft_a3_shori], D.[ft_a3_wbnashi], D.[ft_a3_pnashi], D.[ft_a3_good],
            D.[ft_a3_defect], D.[ft_a4_xray_insp], D.[ft_a4_sat_insp], D.[ft_a4_decap_insp], D.[ft_a4_aucut],
            D.[ft_a4_shori], D.[ft_a4_wbnashi], D.[ft_a4_pnashi], D.[ft_a4_good], D.[ft_a4_defect],
            D.[ft_a5_xray_insp], D.[ft_a5_sat_insp], D.[ft_a5_decap_insp], D.[ft_a5_aucut], D.[ft_a5_shori],
            D.[ft_a5_wbnashi], D.[ft_a5_pnashi], D.[ft_a5_good], D.[ft_a5_defect], D.[tp_xray_insp],
            D.[tp_sat_insp], D.[tp_decap_insp], D.[tp_aucut], D.[tp_shori], D.[tp_wbnashi],
            D.[tp_pnashi], D.[tp_good], D.[tp_defect], D.[tp_xray_insp1], D.[tp_sat_insp1],
            D.[tp_decap_insp1], D.[tp_aucut1], D.[tp_shori1], D.[tp_wbnashi1], D.[tp_pnashi1],
            D.[tp_good1], D.[tp_defect1], D.[tp_m_xray_insp], D.[tp_m_sat_insp], D.[tp_m_decap_insp],
            D.[tp_m_aucut], D.[tp_m_shori], D.[tp_m_wbnashi], D.[tp_m_pnashi], D.[tp_m_good],
            D.[tp_m_defect]";
    }

    public partial class load_lotstatus
    {
        public class LotStatusDto
        {
            public string lotnumber { get; set; }
            public string keepsample { get; set; }
            public string device { get; set; }
            public string dateadded { get; set; }  
            public string status { get; set; }
            public string lot_type { get; set; }
            public string PNASHING { get; set; }
            public string OSNG { get; set; }
            public string FT_A1_NG { get; set; }
            public string FT_A2_NG { get; set; }
            public string FT_A3_NG { get; set; }
            public string FT_A4_NG { get; set; }
            public string FT_A5_NG { get; set; }
            public string TP_NG_DEKI_ONLY { get; set; }
            public string TP_NG_WITH_QAT { get; set; }
            public string TP_M_NG { get; set; }
            public string deki_location { get; set; }
        }

        public class LotStatusEnvelope
        {
            public List<LotStatusDto> items { get; set; }
            public int page { get; set; }
            public int pageSize { get; set; }
            public int recordsTotal { get; set; }      
            public int recordsFiltered { get; set; }   
            public bool hasMore { get; set; }
        }
    }

    public partial class load_special_device
    {
        public class databseloadclass
        {
            public string device { get; set; }
 
        }
    }

    public partial class loadalldata
    {
        public class databseloadclass
        {
            public string id { get; set; }
            public string lotnumber { get; set; }
            public string keepsample { get; set; }
            public string lot_type { get; set; }
            public string status { get; set; }
            public string pkg { get; set; }
            public string device { get; set; }
            public string proceedby { get; set; }
            public string dateadded { get; set; }
            public string deki_location { get; set; }
            public string dateupdated { get; set; }

        }
    }

    public partial class loadalldata_done
    {
        public class databseloadclass
        {
            public string lotnumber { get; set; }
            public string keepsample { get; set; }
            public string device { get; set; }
            public string dateadded { get; set; }   // formatted string for UI
            public string status { get; set; }
            public string lot_type { get; set; }
            public string PNASHING { get; set; }
            public string OSNG { get; set; }
            public string FT_A1_NG { get; set; }
            public string FT_A2_NG { get; set; }
            public string FT_A3_NG { get; set; }
            public string FT_A4_NG { get; set; }
            public string FT_A5_NG { get; set; }
            public string TP_NG_DEKI_ONLY { get; set; }
            public string TP_NG_WITH_QAT { get; set; }
            public string TP_M_NG { get; set; }
            public string deki_location { get; set; }
            public string LOT_STATUS { get; set; }
        }
    }

    public partial class loadalldata_normal
    {
        public class databseloadclass
        {
            public string id { get; set; }
            public string lotnumber { get; set; }
            public string lot_type { get; set; }
            public string deki_keepsampling { get; set; }
            public string pkg { get; set; }
            public string device { get; set; }
            public string proceedby { get; set; }
            public string dateadded { get; set; }
            public string dateupdated { get; set; }
            public string withfeedback { get; set; }
            public string qty { get; set; }
            public string pn { get; set; }
            public string n { get; set; }
            public string remarks { get; set; }
        }
    }

    public partial class loadalldatasummary
    {
        public class databseloadclass
        {
            public string  lotnumber            { get; set; }
            public string  keepsample           { get; set; }
            public string dateadded             { get; set; }
            public string  status               { get; set; }
            public string lot_type              { get; set; }
            public string  Pnshi_Visual_DEKI    { get; set; }
            public string  Pnshi_Xray           { get; set; }
            public string  Pnshi_SAT            { get; set; }
            public string  Pnshi_DECAP          { get; set; }
            public string  OSNG_Visual_DEKI     { get; set; }
            public string  OSNG_Xray            { get; set; }
            public string  OSNG_Sat             { get; set; }
            public string  OSNG_Decap           { get; set; }
            public string  FT_A1_Visual_Deki    { get; set; }
            public string  FT_A1_SAT            { get; set; }
            public string  FT_A1_DECAP          { get; set; }
            public string  FT_A2_Visual_Deki    { get; set; }
            public string  FT_A2_SAT            { get; set; }
            public string  FT_A2_DECAP          { get; set; }
            public string  FT_A3_Visual_Deki    { get; set; }
            public string  FT_A3_SAT            { get; set; }
            public string  FT_A3_DECAP          { get; set; }
            public string  FT_A4_Visual_Deki    { get; set; }
            public string  FT_A4_SAT            { get; set; }
            public string  FT_A4_DECAP          { get; set; }
            public string  TP_Visual_Deki       { get; set; }
            public string  TP_SAT               { get; set; }
            public string  TP_M_Visual_Deki     { get; set; }
        }
    }

    public partial class loadshipping
    {
        public class databseloadclass
        {
            public string lotnumber         { get; set; }
            public string keepsample        { get; set; }
            public string device            { get; set; }
            public string dateadded         { get; set; }
            public string status            { get; set; }
            public string lot_type          { get; set; }
            public string PNASHING          { get; set; }
            public string OSNG              { get; set; }
            public string FT_A1_NG          { get; set; }
            public string FT_A2_NG          { get; set; }
            public string FT_A3_NG          { get; set; }
            public string FT_A4_NG          { get; set; }
            public string FT_A5_NG          { get; set; }
            public string TP_NG_DEKI_ONLY   { get; set; }
            public string TP_NG_WITH_QAT    { get; set; }
            public string TP_M_NG           { get; set; }
            public string LOT_STATUS        { get; set; }
        }
    }
}
