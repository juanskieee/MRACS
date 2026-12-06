using System;
using System.Collections.Generic;

namespace MRACS
{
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
