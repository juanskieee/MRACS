using System;

namespace MRACS
{
    public partial class index
    {
        public class chartdata
        {
            public string name { get; set; }
            public string value { get; set; }

        }

        public class chartdata1
        {
            public string name { get; set; }
            public string value { get; set; }
        }

        public class pkgdropdown
        {
            public string floor { get; set; }
            public string pkg   { get; set; }
        }

        public class pkgdropdown_floor
        {
            public string floor { get; set; }


        }

        public class DropdownContentsClass
        {
            public string id { get; set; }
            public string defect_description { get; set; }
        }

        public class edit_qty_class
        {
            public string qty { get; set; }
        }

        public class DekiData
        {
            public string  status       { get; set; }
            public string  qrdata       { get; set; }
            public string  pkg          { get; set; }
            public string  device       { get; set; }
            public string lotnumber     { get; set; }
            public string LotType       { get; set; }
            public string DekiKeepSampling { get; set; }
            public int DekiKsQty        { get; set; }
            public int DekiInspector    { get; set; }
            public string DekiFbProcess { get; set; }
            public string DekiProcess   { get; set; }
            public string DekiLocation  { get; set; }
            public string DekiDefectType { get; set; }
            public string DekiDefect    { get; set; }
            public string DekiDefectDetails { get; set; }
            public string DekiRemarks   { get; set; }
            public string DekiRankMode  { get; set; }
            public int DekiRecordedBy   { get; set; }
            public DateTime? DekiTimeRecorded { get; set; }
            public string DateUpdated { get; set; }
            public string DekiFb        { get; set; }
            public string DekiIssued    { get; set; }
            public string DekiTrs       { get; set; }
            public string DekiCavity    { get; set; }
            public string DekiFeedbackYn { get; set; }
            public string DekiFloor     { get; set; }
            public int DekiPn           { get; set; }
            public int DekiN            { get; set; }
        }

        public class get_lotstatus_detais
        {
          public string  lotnumber           { get; set; }        
          public string  dateadded           { get; set; }
          public string  status              { get; set; }
          public string  Pnshi_Visual_DEKI   { get; set; }
          public string  Pnshi_Xray          { get; set; }
          public string  Pnshi_SAT           { get; set; }
          public string  Pnshi_DECAP         { get; set; }
          public string  OSNG_Visual_DEKI    { get; set; }
          public string  OSNG_Xray           { get; set; }
          public string  OSNG_Sat            { get; set; }
          public string  OSNG_Decap          { get; set; }
          public string  FT_A1_Visual_Deki   { get; set; }
          public string  FT_A1_SAT           { get; set; }
          public string  FT_A1_DECAP         { get; set; }
          public string  FT_A2_Visual_Deki   { get; set; }
          public string  FT_A2_SAT           { get; set; }
          public string  FT_A2_DECAP         { get; set; }
          public string  FT_A3_Visual_Deki   { get; set; }
          public string  FT_A3_SAT           { get; set; }
          public string  FT_A3_DECAP         { get; set; }
          public string  FT_A4_Visual_Deki   { get; set; }
          public string  FT_A4_SAT           { get; set; }
          public string  FT_A4_DECAP          { get; set; }
          public string  FT_A5_Visual_Deki    { get; set; }
          public string  FT_A5_SAT            { get; set; }
          public string  FT_A5_DECAP          { get; set; }
          public string  TP_Visual_Deki       { get; set; }
          public string  TP_SAT               { get; set; }
          public string  TP_Visual_Deki1      { get; set; }
          public string  TP_M_Visual_Deki     { get; set; }
        }

        public class get_buttons_visibility
        {
            public string pnashing  { get; set; }  
            public string osng      { get; set; }
            public string fta1ng    { get; set; }
            public string fta2ng    { get; set; }
            public string fta3ng    { get; set; }
            public string fta4ng    { get; set; }
            public string fta5ng    { get; set; }
            public string tpng      { get; set; }
            public string tpng1     { get; set; }
            public string tpmng     { get; set; }
          
        }

        public class get_flow
        {
            public string lotnumber  { get; set; }
            public string pnashing   { get; set; }   
            public string osng       { get; set; }   
            public string fta1ng     { get; set; }   
            public string fta2ng     { get; set; }   
            public string fta3ng     { get; set; }   
            public string fta4ng     { get; set; }   
            public string fta5ng     { get; set; }   
            public string tpng       { get; set; }   
            public string tpng1      { get; set; }   
            public string tpmng      { get; set; }
        }
    }
}
