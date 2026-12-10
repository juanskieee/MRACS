<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="index.aspx.cs" Inherits="MRACS.index" EnableSessionState="True" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml" data-bs-theme="light">
<head runat="server">
    <title>MRACS System</title> <!--Added By 13999 Title For Formalism-->

    <link rel="icon" type="image/x-icon" href="../../Assets/Icons/mracs_icon.ico?v=20261209" />
    <link href="../../Scripts/Vendors/bootstrap/css/bootstrap.min.css" rel="stylesheet" />

    <link href="../../Scripts/Vendors/datatables/datatables.min.css" rel="stylesheet" />
    <link href="../../Scripts/Vendors/jquery-confirm/jquery-confirm.css" rel="stylesheet" />
    <%-- Use the SVG stylesheet with all.min.js; no external webfonts are needed. --%>
    <link href="../../Scripts/Vendors/fontawesome/css/svg-with-js.min.css" rel="stylesheet" />


    <link href="../../Scripts/Vendors/lightbox/lightbox.css" rel="stylesheet" />
    <link href="../../Scripts/Vendors/select2/select2.min.css" rel="stylesheet" />
    <link href="../../Styles/index.css?v=20261206c" rel="stylesheet" />
    <link href="../../Styles/layout.css?v=20261206c" rel="stylesheet" />
    <link href="../../Styles/components.css?v=20261206c" rel="stylesheet" />

</head>

<body style="background-color: #9ec2e6">
    <div class="overlay" id="loading_spinner">
        <div class="fas fa-circle-notch fa-spin spinner" style="font-size: 500%; color: white"></div>
        <%--<img src="../../Assets/Loading/loading_12.gif"/>--%>
    </div>


    <form id="form1" runat="server">

        <!-- Modal Login-->
        <div class="modal fade modal-dialog-scrollable" id="staticBackdrop" data-bs-backdrop="static" data-bs-keyboard="false" tabindex="-1" aria-labelledby="staticBackdropLabel" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered"> <!-- Centered The Login Modal-->
                <div class="modal-content">
                    <div class="modal-header" style="background-color: #26648E; color: white">
                        <h1 class="modal-title fs-5" id="staticBackdropLabel">Sign In</h1>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div id="loginForm">
                            <div class="form-group">
                                <div class="form-floating">
                                    <input type="text" class="form-control" id="username" placeholder="ex. 12345" autocomplete="username" />
                                    <label for="username"><i class="fa fa-user"></i>&nbsp;Employee Number</label>
                                </div>

                                <%--  <label for="username"></label>
                            <input type="text" class="form-control" id="username" placeholder="Employee No." />--%>
                            </div>
                            <br />
                            <div class="form-group">
                                <div class="form-floating">
                                    <input type="password" class="form-control" id="password" placeholder="" autocomplete="current-password" />
                                    <label for="password"><i class="fa fa-key"></i>&nbsp;Password</label>
                                </div>


                                <%--<label for="password">Password</label>
                            <input type="password" class="form-control" id="password" placeholder="Password"/>--%>
                            </div>

                        </div>
                    </div>
                    <div class="modal-footer" style="background-color: #26648E; color: white">
                        <button type="button" class="btn" style="background-color: #4F8FC0; color: white" data-bs-dismiss="modal"><i class="fa fa-close"></i>Close</button>
                        <div class="vr"></div>
                        <button type="button" class="btn" style="background-color: #FFE3B3; color: black" id="btn_login"><i class="fa fa-right-to-bracket"></i>Login</button>
                    </div>
                </div>
            </div>
        </div>
         
        <!-- Added by 13999-->
        <!--Modal Remove Prio Lot --> 
        <div class="modal fade" id="removePrioLotModal" data-bs-backdrop="static" data-bs-keyboard="false" tabindex="-1">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content">
                    <div class="modal-header" style="background-color:#26648E;color:white">
                        <h5 class="modal-title">
                        <i class="fa fa-trash"></i>
                            Remove Priority Lot
                        </h5>
                        <button type="button" class="btn-close btn-close-white"data-bs-dismiss="modal"> </button>
                    </div>
                    <div class="modal-body">
                        <p class="mb-0">
                        Are you sure you want to remove this lot from the Priority Lot list?
                        </p>
                        <br />
                    <div class="alert alert-warning mb-0">
                        <strong>Lot Number:</strong>
                        <span id="removeLotNumber"></span>
                    </div>
                </div>
                <div class="modal-footer" style="background-color:#26648E;color:white">
                    <button type="button" class="btn" style="background-color:#4F8FC0;color:white" data-bs-dismiss="modal">
                        <i class="fa fa-times"></i>
                        Close
                    </button>
                    <button type="button" class="btn" id="btnConfirmRemove" style="background-color:#FFE3B3;color:black" onclick="removePrioLot()">
                        <i class="fa fa-trash"></i>
                        Remove
                    </button>
                </div>
                </div>
            </div>
        </div>
        
        <!-- Added By 13999 -->
        <!-- Logout Confirmation Modal -->
        <div class="modal fade" id="logoutModal" data-bs-backdrop="static" data-bs-keyboard="false" tabindex="-1">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content">

                    <div class="modal-header" style="background-color:#26648E;color:white">
                        <h5 class="modal-title">
                            <i class="fa fa-sign-out"></i>
                            Logout Confirmation
                        </h5>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                    </div>

                    <div class="modal-body">
                        <p class="mb-0">
                            Are you sure you want to logout?
                        </p>
                        <br />

                        <div class="alert alert-warning mb-0">
                            <strong>User:</strong>
                            <span id="logoutUser"></span>
                        </div>
                    </div>

                    <div class="modal-footer" style="background-color:#26648E;color:white">
                        <button type="button"
                            class="btn"
                            style="background-color:#4F8FC0;color:white"
                            data-bs-dismiss="modal">
                            <i class="fa fa-times"></i>
                            Cancel
                        </button>

                        <button type="button"
                            class="btn"
                            style="background-color:#FFE3B3;color:black"
                            onclick="confirmLogout()">
                            <i class="fa fa-sign-out"></i>
                            Logout
                        </button>
                    </div>

                </div>
            </div>
        </div>
        
        <!-- Modal Add lot-->
        <div class="modal fade modal-dialog-centered-scrollable modal-lg" id="mdl_addlotlbl" data-bs-backdrop="static" data-bs-keyboard="false" tabindex="-1" aria-labelledby="addlotlbl" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centred">
                <div class="modal-content">

                    <div class="modal-header" style="background-color: #26648E; color: white">
                        <h1 class="modal-title fs-5" id="addlotlbl">Add Lot</h1>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div id="frm_addlot">
                            <h1 class="fs-5">Lot info <span style="color: crimson; font-style: italic">(REQUIRED)</span></h1>
                            <br />
                            <div class="addlot_container">
                                <div class="row gap-3 align-content-center">
                                    <div class="col">
                                        <div class="gap-3">
                                            <div class="row">
                                                <div class="visually-hidden">
                                                    <input type="text" class="form-control" id="txt_status" value="eme" name="txt_status" placeholder="Lot slip QR here" /><div class="invalid-feedback"></div>
                                                </div>

                                                <div class="col p-1" style="text-align: center">
                                                    <h6>TYPE OF LOT</h6>
                                                    <div id="txt_lot_type" class="radio-container">
                                                        <div>
                                                            <input type="radio" id="lotType1" name="lotType" value="1" />
                                                            <label for="lotType1">NORMAL</label>
                                                        </div>

                                                        <div>
                                                            <input type="radio" id="lotType2" name="lotType" value="2" />
                                                            <label for="lotType2">MRANK</label>
                                                        </div>
                                                    </div>
                                                </div>

                                                <div class="col p-1" style="text-align: center">
                                                    <h6>WITH FEEDBACK?</h6>
                                                    <div id="txt_fb" class="radio-container">
                                                        <div>
                                                            <input type="radio" id="fb1" name="feedback" value="1" />
                                                            <label for="fb1">NO</label>
                                                        </div>

                                                        <div>
                                                            <input type="radio" id="fb2" name="feedback" value="2" />
                                                            <label for="fb2">YES</label>
                                                        </div>
                                                    </div>
                                                </div>




                                            </div>
                                            <div class="row">

                                                <div class="col p-1">
                                                    <h6>LOCATION</h6>
                                                    <select class="form-select" id="location-select" aria-label="Keepsample">
                                                        <option value="1">LSI1-1F</option>
                                                        <option value="2">LSI1-2F</option>
                                                        <option value="3">LSI2-1F</option>
                                                        <option value="4">LSI2-2F</option>
                                                        <option value="5">LSI2-3F</option>
                                                        <option value="6">LSI3-1F</option>
                                                        <option value="7">LSI3-2F</option>
                                                        <option value="8">LSI3-3F</option>
                                                        <option value="9">LSI3-4F</option>

                                                    </select>
                                                </div>
                                            </div>
                                            <div class="row">
                                                <div class="col p-1">
                                                    <div class="form-floating">
                                                        <input type="text" class="form-control data-input" id="txt_lotslipqr" name="txt_lotslipqr" placeholder="Use lot slip QCODE" />
                                                        <label for="txt_lotslipqr" id="lbl_lotslip_qr">LotSlip or Chigiri QR</label>
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="row hstack">
                                                <div class=" col p-1">
                                                    <div class="form-floating">
                                                        <input type="text" class="form-control data-input" readonly="readonly" id="txt_pkg" name="txt_pkg" placeholder="" />
                                                        <label for="txt_pkg">Package</label>
                                                    </div>
                                                </div>
                                                <div class=" col p-1">
                                                    <div class="form-floating">
                                                        <input type="text" class="form-control data-input" readonly="readonly" id="txt_device" name="txt_device" placeholder="" />
                                                        <label for="txt_device">Device</label>
                                                    </div>
                                                </div>

                                                <div class=" col p-1">
                                                    <div class="form-floating">
                                                        <input type="text" class="form-control data-input" readonly="readonly" id="txt_lotno" name="txt_lotno" placeholder="" />
                                                        <label for="txt_lotno">Lot Number</label>
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="visually-hidden">
                                                <input type="text" class="form-control data-input" id="txt_proccesedby" name="txt_proccesedby" placeholder="Lot slip QR here" />
                                            </div>

                                            <div class="row align-items-center">
                                                <div class="visually-hidden">
                                                    <%--<input type="text" id="txt_deki_inspector" name="txt_deki_inspector"  value="" />--%>
                                                    <input type="text" id="txt_deki_keepsample" name="txt_deki_keepsample" value="" />
                                                    <input type="text" id="txt_deki_feedback" name="txt_deki_feedback" value="" />
                                                    <input type="text" id="txt_deki_defect" name="txt_deki_defect" value="" />
                                                    <input type="text" id="txt_deki_feedbackprocess" name="txt_deki_feedbackprocess" value="" />
                                                    <input type="text" id="txt_deki_rankmode" name="txt_deki_rankmode" value="" />
                                                    <input type="text" id="txt_deki_floor" name="txt_deki_floor" value="" />
                                                    <input type="text" id="txt_deki_issued" name="txt_deki_issued" value="" />
                                                    <input type="text" id="txt_deki_process" name="txt_deki_process" value="" />
                                                    <input type="text" id="txt_deki_location" name="txt_deki_location" value="" />
                                                    <input type="text" id="txt_deki_defect_type" name="txt_deki_defect_type" value="" />
                                                </div>
                                                <div class="col p-1">
                                                    <div class="form-floating">
                                                        <input type="number" class="form-control data-input" id="txt_deki_inspector" name="txt_deki_inspector" value="" />
                                                        <label for="txt_deki_inspector">Inspector</label>
                                                    </div>
                                                </div>

                                                <div class="col p-1">
                                                    <h6>KEEPSAMPLE</h6>
                                                    <select class="form-select" id="keepsample-select" aria-label="Keepsample">
                                                        <option value="1">3 PCS GOOD</option>
                                                        <option value="2">5 SIDE NG</option>
                                                        <option value="3">BIN 17</option>
                                                        <option value="3">BIN 19</option>
                                                        <option value="3">BALL SCANNING NG</option>
                                                        <option value="4">FT A1</option>
                                                        <option value="5">FT A2</option>
                                                        <option value="6">FT A3</option>
                                                        <option value="7">FT A4</option>
                                                        <option value="8">FT A5</option>
                                                        <option value="9">FT NG</option>
                                                        <option value="4">FT A1 RETEST</option>
                                                        <option value="5">FT A2 RETEST</option>
                                                        <option value="6">FT A3 RETEST</option>
                                                        <option value="7">FT A4 RETEST</option>
                                                        <option value="8">FT A5 RETEST</option>
                                                        <option value="10">FT RETEST NG</option>
                                                        <option value="11">FT VISUAL</option>
                                                        <option value="12">GOOD SAMPLE</option>
                                                        <option value="12">MANUAL GOOD SAMPLE</option>
                                                        <option value="13">HEAT SINK NG</option>
                                                        <option value="14">LEAD SCAN NG</option>
                                                        <option value="15">MARKER NG</option>
                                                        <option value="16">MARKING NG</option>
                                                        <option value="17">MECHA TP</option>
                                                        <option value="18">MOLD</option>
                                                        <option value="19">OS NG</option>
                                                        <option value="20">PNASHI NG</option>
                                                        <option value="21">TP NG</option>
                                                        <option value="22">TP VISUAL</option>
                                                    </select>
                                                </div>
                                            </div>

                                            <div class="row align-items-center">
                                                <div class="col p-1">
                                                    <div class="form-floating">
                                                        <input type="number" class="form-control data-input" id="txt_deki_ks_qty" name="txt_deki_ks_qty" value="" />
                                                        <label for="txt_deki_ks_qty">KS QTY</label>
                                                    </div>
                                                </div>

                                                <div class="col p-1">
                                                    <div class="form-floating">
                                                        <input type="number" class="form-control data-input" id="txt_deki_pn" name="txt_deki_pn" value="" />
                                                        <label for="txt_deki_pn">PN</label>
                                                    </div>
                                                </div>

                                                <div class="col p-1">
                                                    <div class="form-floating">
                                                        <input type="number" class="form-control data-input" id="txt_deki_n" name="txt_deki_n" value="" />
                                                        <label for="txt_deki_n">N</label>
                                                    </div>
                                                </div>

                                            </div>

                                            <div class="row align-items-center">
                                                <div class="col p-1">
                                                    <div class="form-floating">
                                                        <textarea class="form-control data-input" id="txt_deki_remarks" name="txt_deki_remarks" rows="4"></textarea>
                                                        <label for="txt_deki_remarks">REMARKS</label>
                                                    </div>
                                                </div>
                                            </div>


                                        </div>
                                    </div>


                                    <div class="col" id="with-feedback">
                                        <div class="row g-3" style="text-align: center">
                                            <div class="row">
                                                <div class="col p-1">
                                                    <div class="p-1">
                                                        <h6>PROCESS</h6>
                                                        <select class="form-select" id="process-select" aria-label="Keepsample">
                                                            <option value="1">COMMON</option>
                                                            <option value="1">PROGRESSIVE</option>
                                                            <option value="1">DC/MT/BG</option>
                                                            <option value="2">DB</option>
                                                            <option value="3">WB</option>
                                                            <option value="3">MP/ TC</option>
                                                            <option value="3">PL</option>
                                                            <option value="4">FL</option>
                                                            <option value="5">SINGULATION</option>
                                                            <option value="6">FT</option>
                                                            <option value="7">TP</option>
                                                            <option value="7">SH</option>

                                                        </select>
                                                    </div>
                                                    <div class="p-1">
                                                        <h6>DEFECT TYPE</h6>
                                                        <select class="form-select" id="defecttype-select" aria-label="Keepsample">
                                                            <option value="1">N/A</option>
                                                            <option value="1">CRITICAL</option>
                                                            <option value="2">MAJOR</option>
                                                            <option value="3">MINOR</option>

                                                        </select>
                                                    </div>
                                                    <div class="p-1">
                                                        <h6>DEFECT</h6>
                                                        <select class="form-select" id="defect-select" aria-label="Keepsample">
                                                            <option value="1">N/A</option>
                                                        </select>
                                                    </div>
                                                    <div class="p-1">
                                                        <div class="form-floating">
                                                            <textarea class="form-control data-input" id="txt_deki_defect_details" name="txt_deki_defect_details" rows="4"></textarea>
                                                            <label for="txt_deki_defect_details">Defect Details</label>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="row">
                                                <div class="col p-1">
                                                    <h6>FEEDBACK</h6>
                                                    <select class="form-select" id="feedback-select" aria-label="Keepsample">
                                                        <option value="1">NO</option>
                                                        <option value="2">YES</option>
                                                    </select>
                                                    <h6>FEEDBACK PROCESS</h6>
                                                    <select class="form-select" id="feedbackprocess-select" aria-label="Keepsample">
                                                        <option value="1">N/A</option>
                                                        <option value="2">DC</option>
                                                        <option value="3">DB</option>
                                                        <option value="4">WB</option>
                                                        <option value="5">MP</option>
                                                        <option value="6">PL</option>
                                                        <option value="7">FL</option>
                                                        <option value="8">FT</option>
                                                        <option value="9">INSP</option>
                                                        <option value="10">SH</option>
                                                        <option value="11">CB</option>
                                                        <option value="12">TC</option>
                                                        <option value="13">FYI</option>
                                                        <option value="14">FQI</option>
                                                        <option value="15">TE</option>
                                                    </select>
                                                </div>
                                                <div class="col p-1">
                                                    <h6>RANK MODE</h6>
                                                    <select class="form-select" id="rankmode-select" aria-label="Keepsample">
                                                        <option value="1">A</option>
                                                        <option value="2">B</option>
                                                        <option value="2">C</option>
                                                    </select>
                                                    <h6>FLOOR</h6>
                                                    <select class="form-select" id="floor-select" aria-label="Keepsample">
                                                        <option value="1">N/A</option>
                                                        <option value="1">LSI1-1F</option>
                                                        <option value="2">LSI1-2F</option>
                                                        <option value="3">LSI2-1F</option>
                                                        <option value="4">LSI2-2F</option>
                                                        <option value="5">LSI2-3F</option>
                                                        <option value="6">LSI3-1F</option>
                                                        <option value="7">LSI3-2F</option>
                                                        <option value="7">LSI3-3F</option>
                                                        <option value="7">LSI3-4F</option>
                                                    </select>
                                                </div>

                                            </div>

                                            <div class="row">
                                                <div class="col p-1">
                                                    <div class="form-floating">
                                                        <input type="text" class="form-control data-input" id="txt_deki_cavity" name="txt_deki_cavity" value="" />
                                                        <label for="txt_deki_cavity">Cavity</label>
                                                    </div>
                                                    <div class="p-1">
                                                        <h6>ISSUED</h6>
                                                        <select class="form-select" id="issued-select" aria-label="Issued">
                                                            <option value="1">N/A</option>
                                                            <option value="1">AQI</option>
                                                            <option value="2">TRC</option>
                                                        </select>
                                                    </div>


                                                    <%-- time recorded --%>
                                                    <%-- recorded by --%>

                                                    <div class="form-floating">
                                                        <textarea class="form-control data-input" id="txt_deki_tr" name="txt_deki_tr" rows="4"></textarea>
                                                        <label for="txt_deki_tr">Treatment Result</label>
                                                    </div>

                                                </div>
                                            </div>

                                        </div>
                                    </div>



                                    <div class="col" id="with-feedback-evidence">
                                        <div class="row">
                                            <div class="col p-1">
                                                <div class="shadow-sm p-1 mb-2 bg-body-tertiary rounded card">
                                                    <div class="text-center"><b>PICTURE 1</b></div>
                                                    <hr />

                                                    <img id="png_imgUpload_28" src="../../Assets/Images/default.png" alt="Double-click to upload" style="cursor: pointer; width: auto; height: 150px;" />
                                                </div>
                                            </div>

                                            <div class="col p-1">
                                                <div class="shadow-sm p-1 mb-2 bg-body-tertiary rounded card">
                                                    <div class="text-center"><b>PICTURE 2</b></div>
                                                    <hr />
                                                    <img id="png_imgUpload_29" src="../../Assets/Images/default.png" alt="Double-click to upload" style="cursor: pointer; width: auto; height: 150px;" />
                                                </div>
                                            </div>
                                        </div>

                                    </div>

                                </div>

                                <asp:FileUpload ID="fileInput28" AllowMultiple="true" accept="image/*" runat="server" Style="display: none" />
                                <asp:FileUpload ID="fileInput29" AllowMultiple="true" accept="image/*" runat="server" Style="display: none" />

                                <hr />



                                <div class="visually-hidden">
                                    <input type="text" class="form-control data-input" id="p_checkbox_t" name="p_checkbox_t" />
                                    <input type="text" class="form-control data-input" id="txt_deki_keepsample_from_db" name="txt_deki_keepsample_from_db" />
                                </div>
                                <div class="visually-hidden">
                                    <input type="text" class="form-control data-input" id="os_checkbox_t" name="os_checkbox_t" />
                                </div>
                                <div class="visually-hidden">
                                    <input type="text" class="form-control data-input" id="fta1_checkbox_t" name="fta1_checkbox_t" />
                                </div>
                                <div class="visually-hidden">
                                    <input type="text" class="form-control data-input" id="fta2_checkbox_t" name="fta2_checkbox_t" />
                                </div>
                                <div class="visually-hidden">
                                    <input type="text" class="form-control data-input" id="fta3_checkbox_t" name="fta3_checkbox_t" />
                                </div>
                                <div class="visually-hidden">
                                    <input type="text" class="form-control data-input" id="fta4_checkbox_t" name="fta4_checkbox_t" />
                                </div>
                                <div class="visually-hidden">
                                    <input type="text" class="form-control data-input" id="fta5_checkbox_t" name="fta5_checkbox_t" />
                                </div>
                                <div class="visually-hidden">
                                    <input type="text" class="form-control data-input" id="tp_checkbox_t" name="tp_checkbox_t" />
                                </div>
                                <div class="visually-hidden">
                                    <input type="text" class="form-control data-input" id="tp_checkbox_t1" name="tp_checkbox_t1" />
                                </div>
                                <div class="visually-hidden">
                                    <input type="text" class="form-control data-input" id="tp_m_checkbox_t" name="tp_m_checkbox_t" />
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="container visually-hidden" id="required_forms">
                        <h1 class="fs-5">Select required forms <span style="color: crimson; font-style: italic"></span></h1>
                        <br />
                        <div class="row row-cols-2">
                            <div class="col">

                                <input class="form-check-input" type="checkbox" data-target="#p_checkbox_t" value="" id="p_checkbox" name="p_checkbox" />
                                <label class="form-check-label" for="p_checkbox">
                                    Pnash NG
                                </label>
                            </div>
                            <div class="col">

                                <input class="form-check-input" type="checkbox" value="" data-target="#os_checkbox_t" id="os_checkbox" name="os_checkbox" />
                                <label class="form-check-label" for="os_checkbox">
                                    OS NG
                                </label>
                            </div>
                            <div class="col">

                                <input class="form-check-input" type="checkbox" value="" data-target="#fta1_checkbox_t" id="fta1_checkbox" name="fta1_checkbox" />
                                <label class="form-check-label" for="fta1_checkbox">
                                    FT A1 NG
                                </label>
                            </div>
                            <div class="col">

                                <input class="form-check-input" type="checkbox" value="" data-target="#fta2_checkbox_t" id="fta2_checkbox" name="fta2_checkbox" />
                                <label class="form-check-label" for="fta2_checkbox">
                                    FT A2 NG
                                </label>
                            </div>
                            <div class="col">

                                <input class="form-check-input" type="checkbox" value="" data-target="#fta3_checkbox_t" id="fta3_checkbox" name="fta3_checkbox" />
                                <label class="form-check-label" for="fta3_checkbox">
                                    FT A3 NG
                                </label>
                            </div>
                            <div class="col">

                                <input class="form-check-input" type="checkbox" value="" data-target="#fta4_checkbox_t" id="fta4_checkbox" name="fta4_checkbox" />
                                <label class="form-check-label" for="fta4_checkbox">
                                    FT A4 NG
                                </label>
                            </div>
                            <div class="col">

                                <input class="form-check-input" type="checkbox" value="" data-target="#fta5_checkbox_t" id="fta5_checkbox" name="fta5_checkbox" />
                                <label class="form-check-label" for="fta5_checkbox">
                                    FT A5 NG
                                </label>
                            </div>
                            <div class="col">

                                <input class="form-check-input" type="checkbox" value="" data-target="#tp_checkbox_t" id="tp_checkbox" name="tp_checkbox" />
                                <label class="form-check-label" for="tp_checkbox">
                                    TP NG with QAT
                                </label>
                            </div>
                            <div class="col">

                                <input class="form-check-input" type="checkbox" value="" data-target="#tp_checkbox_t1" id="tp_checkbox_t11" name="tp_checkbox_t11" />
                                <label class="form-check-label" for="tp_checkbox_t11">
                                    TP NG DEKI
                                </label>
                            </div>
                            <div class="col">

                                <input class="form-check-input" type="checkbox" value="" data-target="#tp_m_checkbox_t" id="tp_m_checkbox" name="tp_m_checkbox" />
                                <label class="form-check-label" for="tp_m_checkbox">
                                    TP MECHA NG
                                </label>
                            </div>
                            <br />
                        </div>
                    </div>
                    <br />
                    <div class="modal-footer" style="background-color: #26648E; color: white">
                        <button type="button" class="btn" style="background-color: #4F8FC0; color: white" data-bs-dismiss="modal" id="btn_close_addlot">Close</button>
                        <div class="vr"></div>
                        <button type="button" class="btn" style="background-color: #FFE3B3; color: black" id="btn_addlot">Add</button>
                        <button type="button" class="btn" style="background-color: #FFE3B3; color: black" id="btn_addlot_update">Save</button>
                    </div>
                </div>
            </div>
        </div>

        <!--Modal EDIT PINASH-->
        <div class="modal fade modal-dialog-scrollable modal-xl" id="mdl_visual_deki" data-bs-backdrop="static" data-bs-keyboard="false" tabindex="-1" aria-labelledby="mdl_editpinashilbl" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content">
                    <div class="modal-header" style="background-color: #26648E; color: white">
                        <h1 class="modal-title fs-5" id="mdl_editpinashilbl">Edit PNASH NG</h1>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div id="frm_editpinashi">
                            <div class="pinashi_container">
                                <div class="row">
                                    <div class="col-md-5">
                                        <div class="p-1">
                                            <div class="form-floating">
                                                <input type="text" class="form-control data-input" id="txt_png_lotnumber" name="txt_png_lotnumber" readonly="readonly" placeholder="ex. 123" value="0" />
                                                <label for="txt_png_lotnumber">Lotnumber</label>
                                            </div>
                                        </div>
                                        <div id="pnash_deki_user">
                                            <div class="p-1">
                                                <div class="form-floating">
                                                    <input type="number" class="form-control data-input" id="txt_png_actqty" name="txt_png_actqty" placeholder="ex. 123" value="0" />
                                                    <label for="txt_png_actqty" id="lbl_png_actqty">PNASHI NG Actual Qty.</label>
                                                </div>
                                            </div>

                                            <div class="input-group">
                                                <div class="hstack">
                                                    <div class="p-1">
                                                        <div class="form-floating">
                                                            <input type="number" class="form-control data-input" id="txt_png_v_pn" name="txt_png_v_pn" placeholder="ex. 123" value="0" />
                                                            <label for="txt_png_v_pn">Visual(DEKI) Pn</label>
                                                        </div>
                                                    </div>

                                                    <div class="p-1">
                                                        <div class="form-floating">
                                                            <input type="number" class="form-control data-input" id="txt_png_v_n" name="txt_png_v_n" placeholder="ex. 123" value="0" />
                                                            <label for="txt_png_v_n">Visual(DEKI) N</label>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>

                                        <div id="pnash_xray_user">
                                            <div class="input-group">
                                                <div class="hstack">
                                                    <div class="p-1">
                                                        <div class="form-floating">
                                                            <input type="number" class="form-control data-input" id="txt_png_xray_pn" name="txt_png_xray_pn" placeholder="ex. 123" value="0" />
                                                            <label for="txt_png_xray_pn">Xray Pn</label>
                                                        </div>
                                                    </div>

                                                    <div class="p-1">
                                                        <div class="form-floating">
                                                            <input type="number" class="form-control data-input" id="txt_png_xray_n" name="txt_png_xray_n" placeholder="ex. 123" value="0" />
                                                            <label for="txt_png_xray_n">Xray N</label>
                                                        </div>
                                                    </div>
                                                    <div class="p-1">
                                                        <div class="form-floating">
                                                            <input type="number" class="form-control data-input" id="txt_png_xray_inspector" name="txt_png_xray_inspector" placeholder="ex. 123" value="0" />
                                                            <label for="txt_png_xray_inspector">Xray Inspector</label>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>

                                        <div id="pnash_sat_user">
                                            <div class="input-group">
                                                <div class="hstack">
                                                    <div class="p-1">
                                                        <div class="form-floating">
                                                            <input type="number" class="form-control data-input" id="txt_png_sat_pn" name="txt_png_sat_pn" placeholder="ex. 123" value="0" />
                                                            <label for="txt_png_sat_pn">SAT Pn</label>
                                                        </div>
                                                    </div>

                                                    <div class="p-1">
                                                        <div class="form-floating">
                                                            <input type="number" class="form-control data-input" id="txt_png_sat_n" name="txt_png_sat_n" placeholder="ex. 123" value="0" />
                                                            <label for="txt_png_sat_n">SAT N</label>
                                                        </div>
                                                    </div>
                                                    <div class="p-1">
                                                        <div class="form-floating">
                                                            <input type="number" class="form-control data-input" id="txt_png_sat_inspector" name="txt_png_sat_inspector" placeholder="ex. 123" value="0" />
                                                            <label for="txt_png_sat_inspector">SAT Inspector</label>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>

                                        <div id="pnash_decap_user">
                                            <div class="input-group">
                                                <div class="hstack">
                                                    <div class="p-1">
                                                        <div class="form-floating">
                                                            <input type="number" class="form-control data-input" id="txt_png_decap_pn" name="txt_png_decap_pn" placeholder="ex. 123" value="0" />
                                                            <label for="txt_png_decap_pn">DECAP Pn</label>
                                                        </div>
                                                    </div>

                                                    <div class="p-1">
                                                        <div class="form-floating">
                                                            <input type="number" class="form-control data-input" id="txt_png_decap_n" name="txt_png_decap_n" placeholder="ex. 123" value="0" />
                                                            <label for="txt_png_decap_n">DECAP N</label>
                                                        </div>
                                                    </div>
                                                    <div class="p-1">
                                                        <div class="form-floating">
                                                            <input type="number" class="form-control data-input" id="txt_png_decap_inspector" name="txt_png_decap_inspector" placeholder="ex. 123" value="0" />
                                                            <label for="txt_png_decap_inspector">DECAP Inspector</label>
                                                        </div>
                                                    </div>

                                                </div>
                                            </div>
                                            <div class="p-1">
                                                <div class="form-floating">
                                                    <input type="number" class="form-control data-input" id="txt_png_good" name="txt_png_good" placeholder="ex. 123" value="0" />
                                                    <label for="txt_png_good">Good</label>
                                                </div>
                                            </div>
                                            <div class="p-1">
                                                <div class="form-floating">
                                                    <input type="text" class="form-control data-input" id="txt_png_aucut" name="txt_png_aucut" placeholder="ex. 123" value="0" />
                                                    <label for="txt_png_aucut">Au Cut</label>
                                                </div>
                                            </div>
                                            <div class="p-1">
                                                <div class="form-floating">
                                                    <input type="text" class="form-control data-input" id="txt_png_shori" name="txt_png_shori" placeholder="ex. 123" value="0" />
                                                    <label for="txt_png_shori">Shori</label>
                                                </div>
                                            </div>
                                            <div class="p-1">
                                                <div class="form-floating">
                                                    <input type="text" class="form-control data-input" id="txt_png_wbnashi" name="txt_png_wbnashi" placeholder="ex. 123" value="0" />
                                                    <label for="txt_png_wbnashi">WB Nashi</label>
                                                </div>
                                            </div>
                                            <div class="p-1">
                                                <div class="form-floating">
                                                    <input type="text" class="form-control data-input" id="txt_png_pnashi" name="txt_png_pnashi" placeholder="ex. 123" value="0" />
                                                    <label for="txt_png_pnashi">P Nashi</label>
                                                </div>
                                            </div>
                                         <%--   <div class="p-1">
                                                <div class="form-floating">
                                                    <input type="number" class="form-control data-input" id="txt_png_good" name="txt_png_good" placeholder="ex. 123" value="0" />
                                                    <label for="txt_png_good">Good</label>
                                                </div>
                                            </div>--%>
                                            <div class="p-1">
                                                <div class="form-floating">
                                                    <input type="text" class="form-control data-input" id="txt_png_defect" name="txt_png_defect" placeholder="ex. 123" value="0" />
                                                    <label for="txt_png_defect">Defect</label>
                                                </div>
                                            </div>
                                        </div>

                                        <div class="p-1">
                                            <div class="form-floating visually-hidden">
                                                <input type="number" class="form-control data-input" id="txt_png_analysisby" name="txt_png_analysis_by" placeholder="ex. 12345" />
                                                <label for="txt_png_analysis_by">Analysis By</label>
                                            </div>
                                        </div>
                                        <div class="p-1">
                                            <div class="form-floating visually-hidden">
                                                <input type="text" class="form-control data-input" id="txt_png_save" name="txt_png_save" placeholder="ex. 12345" />
                                                <label for="txt_png_save">save type</label>
                                            </div>
                                        </div>

                                        <div class="visually-hidden">
                                            <input type="text" class="form-control data-input" id="txt_png_updated_by" name="txt_png_updated_by" placeholder="" />
                                        </div>
                                        <div class="visually-hidden">
                                            <input type="text" class="form-control data-input" id="txt_png_type" name="txt_png_type" placeholder="" />
                                        </div>
                                    </div>

                                    <div class="col-md-7">
                                        <div class="vstack">
                                            <div class="hstack">
                                                <div class="p-2">
                                                    <div class="shadow p-3 mb-1 bg-body-tertiary rounded card" id="img1">
                                                        <div class="text-center"><b>DEKI VISUAL INSP. EVIDENCE</b></div>
                                                        <hr />

                                                        <img id="png_imgUpload_1" src="../../Assets/Images/default.png" alt="Double-click to upload" style="cursor: pointer; width: 250px; height: 150px;" />
                                                    </div>
                                                </div>

                                                <div class="p-2">
                                                    <div class="shadow p-3 mb-1 bg-body-tertiary rounded card" id="img2">
                                                        <div class="text-center"><b>XRAY EVIDENCE</b></div>
                                                        <hr />
                                                        <img id="png_imgUpload_2" src="../../Assets/Images/default.png" alt="Double-click to upload" style="cursor: pointer; width: 250px; height: 150px;" />
                                                    </div>
                                                </div>
                                            </div>

                                            <div class="hstack">
                                                <div class="p-2">
                                                    <div class="shadow p-3 mb-1 bg-body-tertiary rounded card" id="img3">
                                                        <div class="text-center"><b>SAT EVIDENCE</b></div>
                                                        <hr />
                                                        <img id="png_imgUpload_3" src="../../Assets/Images/default.png" alt="Double-click to upload" style="cursor: pointer; width: 250px; height: 150px;" />
                                                    </div>
                                                </div>

                                                <div class="p-2">
                                                    <div class="shadow p-3 mb-1 bg-body-tertiary rounded card" id="img4">
                                                        <div class="text-center"><b>DECAP EVIDENCE</b></div>
                                                        <hr />
                                                        <img id="png_imgUpload_4" src="../../Assets/Images/default.png" alt="Double-click to upload" style="cursor: pointer; width: 250px; height: 150px;" />
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="hstack">
                                                <div class="p-2">
                                                    <div class="shadow p-3 mb-1 bg-body-tertiary rounded card" id="img5">
                                                        <div class="text-center"><b>2ND BOND INSPECTION</b></div>
                                                        <hr />
                                                        <img id="png_imgUpload_5" src="../../Assets/Images/default.png" alt="Double-click to upload" style="cursor: pointer; width: 250px; height: 150px;" />
                                                    </div>
                                                </div>

                                                <div class="p-2">
                                                    <div class="shadow p-3 mb-1 bg-body-tertiary rounded card" id="img6">
                                                        <div class="text-center"><b>2ND BOND INSPECTION</b></div>
                                                        <hr />
                                                        <img id="png_imgUpload_6" src="../../Assets/Images/default.png" alt="Double-click to upload" style="cursor: pointer; width: 250px; height: 150px;" />
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <asp:FileUpload ID="fileInput1" AllowMultiple="true" accept="image/*" runat="server" Style="display: none" />
                        <asp:FileUpload ID="fileInput2" AllowMultiple="true" accept="image/*" runat="server" Style="display: none" />
                        <asp:FileUpload ID="fileInput3" AllowMultiple="true" accept="image/*" runat="server" Style="display: none" />
                        <asp:FileUpload ID="fileInput4" AllowMultiple="true" accept="image/*" runat="server" Style="display: none" />
                        <asp:FileUpload ID="fileInput5" AllowMultiple="true" accept="image/*" runat="server" Style="display: none" />
                        <asp:FileUpload ID="fileInput6" AllowMultiple="true" accept="image/*" runat="server" Style="display: none" />
                    </div>
                    <div class="modal-footer" style="background-color: #26648E; color: white">
                        <button type="button" class="btn" style="background-color: #4F8FC0; color: white" data-bs-dismiss="modal" id="btn_close_pinashi">Close</button>
                        <div class="vr"></div>
                        <button type="button" class="btn" style="background-color: #FFE3B3; color: black" id="btn_pinashi">Save</button>
                    </div>
                </div>
            </div>
        </div>

        <!-- Modal Edit lot-->
        <div class="modal fade modal-lg" id="mdl_editlotlbl" data-bs-backdrop="static" data-bs-keyboard="false" tabindex="-1" aria-labelledby="addlotlbl" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content">
                    <div class="modal-header" style="background-color: #26648E; color: white">
                        <h1 class="modal-title fs-5" id="editlotlbl">Edit Lot</h1>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div id="frm_editlot">
                            <h1 class="fs-5">Lot info</h1>
                            <br />
                            <div class="addlot_container">
                                <div class="vstack gap-3 align-content-center">
                                    <div class="hstack gap-3">
                                        <%--<div class="p-1"><input type="text" class="form-control data-input" readonly="readonly" id="txt_device" name="txt_device" placeholder="Device"/></div>--%>
                                    </div>
                                    <div class="hstack gap-3">
                                        <div class="p-1">
                                            <div class="form-floating position-relative">
                                                <input type="text" class="form-control data-input" id="txt_lotno_edit" name="txt_lotno" placeholder="Use lot slip QCODE" />
                                                <label for="txt_lotno_edit">LotSlip or Chigiri QR</label>
                                                <button type="button" id="clear-search1" class="btn btn-secondary position-absolute top-50 end-0 translate-middle-y" style="border: none; background: transparent; display: none; color: black"><i class="fa fa-xmark"></i></button>
                                            </div>
                                        </div>
                                        <%--<div class="p-1"><div class="form-floating">
                                          <input type="number" class="form-control data-input visually-hidden" id="txt_qty" name="txt_qty" placeholder="ex. 123"/>
                                          <label for="txt_qty">Quantity</label>
                                        </div></div>--%>
                                        <%--<div class="p-1"><input type="number" class="form-control data-input" id="txt_qty" name="txt_qty" placeholder="Actual Quantity"/></div>--%>
                                    </div>
                                    <hr />
                                    <div class="visually-hidden">
                                        <input type="text" class="form-control data-input" id="p_checkbox_t1" name="p_checkbox_t" />
                                    </div>
                                    <div class="visually-hidden">
                                        <input type="text" class="form-control data-input" id="os_checkbox_t1" name="os_checkbox_t" />
                                    </div>
                                    <div class="visually-hidden">
                                        <input type="text" class="form-control data-input" id="fta1_checkbox_t1" name="fta1_checkbox_t" />
                                    </div>
                                    <div class="visually-hidden">
                                        <input type="text" class="form-control data-input" id="fta2_checkbox_t1" name="fta2_checkbox_t" />
                                    </div>
                                    <div class="visually-hidden">
                                        <input type="text" class="form-control data-input" id="fta3_checkbox_t1" name="fta3_checkbox_t" />
                                    </div>
                                    <div class="visually-hidden">
                                        <input type="text" class="form-control data-input" id="fta4_checkbox_t1" name="fta4_checkbox_t" />
                                    </div>
                                    <div class="visually-hidden">
                                        <input type="text" class="form-control data-input" id="fta5_checkbox_t1" name="fta5_checkbox_t" />
                                    </div>
                                    <div class="visually-hidden">
                                        <input type="text" class="form-control data-input" id="tp_checkbox_t111" name="tp_checkbox_t" />
                                    </div>
                                    <div class="visually-hidden">
                                        <input type="text" class="form-control data-input" id="tp_checkbox_t1111" name="tp_checkbox_t1" />
                                    </div>
                                    <div class="visually-hidden">
                                        <input type="text" class="form-control data-input" id="tp_m_checkbox_t1" name="tp_m_checkbox_t" />
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="container">
                            <h1 class="fs-5">Select required forms</h1>
                            <br />
                            <div class="row row-cols-2">
                                <div class="col">

                                    <input class="form-check-input" type="checkbox" data-target="#p_checkbox_t1" value="" id="p_checkbox_edit" name="p_checkbox" />
                                    <label class="form-check-label" for="p_checkbox">
                                        Pnash NG
                                    </label>
                                </div>
                                <div class="col">

                                    <input class="form-check-input" type="checkbox" value="" data-target="#os_checkbox_t1" id="os_checkbox_edit" name="os_checkbox" />
                                    <label class="form-check-label" for="os_checkbox">
                                        OS NG
                                    </label>
                                </div>
                                <div class="col">

                                    <input class="form-check-input" type="checkbox" value="" data-target="#fta1_checkbox_t1" id="fta1_checkbox_edit" name="fta1_checkbox" />
                                    <label class="form-check-label" for="fta1_checkbox">
                                        FT A1 NG
                                    </label>
                                </div>
                                <div class="col">

                                    <input class="form-check-input" type="checkbox" value="" data-target="#fta2_checkbox_t1" id="fta2_checkbox_edit" name="fta2_checkbox" />
                                    <label class="form-check-label" for="fta2_checkbox">
                                        FT A2 NG
                                    </label>
                                </div>
                                <div class="col">

                                    <input class="form-check-input" type="checkbox" value="" data-target="#fta3_checkbox_t1" id="fta3_checkbox_edit" name="fta3_checkbox" />
                                    <label class="form-check-label" for="fta3_checkbox">
                                        FT A3 NG
                                    </label>
                                </div>
                                <div class="col">

                                    <input class="form-check-input" type="checkbox" value="" data-target="#fta4_checkbox_t1" id="fta4_checkbox_edit" name="fta4_checkbox" />
                                    <label class="form-check-label" for="fta4_checkbox">
                                        FT A4 NG
                                    </label>
                                </div>
                                <div class="col">

                                    <input class="form-check-input" type="checkbox" value="" data-target="#fta5_checkbox_t1" id="fta5_checkbox_edit" name="fta5_checkbox" />
                                    <label class="form-check-label" for="fta5_checkbox">
                                        FT A5 NG
                                    </label>
                                </div>
                                <div class="col">

                                    <input class="form-check-input" type="checkbox" value="false" data-target="#tp_checkbox_t111" id="tp_checkbox_edit" name="tp_checkbox" />
                                    <label class="form-check-label" for="tp_checkbox">
                                        TP NG with QAT
                                    </label>
                                </div>
                                <div class="col">

                                    <input class="form-check-input" type="checkbox" value="" data-target="#tp_checkbox_t1111" id="tp_checkbox_t11_edit" name="tp_checkbox_t11" />
                                    <label class="form-check-label" for="tp_checkbox_t11">
                                        TP NG DEKI
                                    </label>
                                </div>
                                <div class="col">

                                    <input class="form-check-input" type="checkbox" value="" data-target="#tp_m_checkbox_t1" id="tp_m_checkbox_edit" name="tp_m_checkbox" />
                                    <label class="form-check-label" for="tp_m_checkbox">
                                        TP MECHA NG
                                    </label>
                                </div>
                                <br />
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer" style="background-color: #26648E; color: white">
                        <button type="button" class="btn" style="background-color: #4F8FC0; color: white" data-bs-dismiss="modal" id="btn_close_edit">Close</button>
                        <div class="vr"></div>
                        <button type="button" class="btn" style="background-color: #FFE3B3; color: black" id="btn_edit_lot">Add</button>
                    </div>
                </div>
            </div>
        </div>

        <!-- Modal Add Qty-->
        <div class="modal fade modal-dialog-centered-scrollable modal-lg" id="mdl_edit_qty" data-bs-backdrop="static" data-bs-keyboard="false" tabindex="-1" aria-labelledby="edit_qty_lbl" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content">
                    <div class="modal-header" style="background-color: #26648E; color: white">
                        <h1 class="modal-title fs-5" id="edit_qty_lbl">Lot Quantity</h1>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div id="frm_edit_qty">
                            <h1 class="fs-5"></h1>
                            <br />
                            <div class="add_qty_container">
                                <div class="vstack gap-3 align-content-center">
                                    <div class="hstack gap-3">
                                        <%--<div class="p-1"><input type="text" class="form-control data-input" readonly="readonly" id="txt_device" name="txt_device" placeholder="Device"/></div>--%>
                                    </div>
                                    <div class="hstack gap-3">
                                        <div class="p-1">
                                            <div class="form-floating">
                                                <input type="text" class="form-control data-input" id="txt_lotno_qty" name="txt_lotno_qty" readonly="readonly" placeholder="" maxlength="10" />
                                                <label for="txt_lotno">Lot Number</label>
                                            </div>
                                        </div>

                                        <div class="p-1">
                                            <div class="form-floating">
                                                <input type="text" class="form-control data-input" id="txt_keepsample_qty" name="txt_keepsample_qty" readonly="readonly" placeholder="" />
                                                <label for="txt_keepsample_qty">Keep Sampling</label>
                                            </div>
                                        </div>

                                        <div class="p-1">
                                            <div class="form-floating">
                                                <input type="text" class="form-control data-input" id="txt_status_qty" name="txt_status_qty" readonly="readonly" placeholder="" />
                                                <label for="txt_status_qty">Flow</label>
                                            </div>
                                        </div>

                                        <div class="p-1">
                                            <div class="form-floating">
                                                <input type="number" class="form-control data-input " id="txt_qty" name="txt_qty" placeholder="ex. 123" />
                                                <label for="txt_qty">Quantity</label>
                                            </div>
                                        </div>
                                        <%--<div class="p-1"><input type="number" class="form-control data-input" id="txt_qty" name="txt_qty" placeholder="Actual Quantity"/></div>--%>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer" style="background-color: #26648E; color: white">
                        <button type="button" class="btn" style="background-color: #4F8FC0; color: white" data-bs-dismiss="modal" id="btn_close_qty">Close</button>
                        <div class="vr"></div>
                        <button type="button" class="btn" style="background-color: #FFE3B3; color: black" id="btn_qty_lot">Save</button>
                    </div>
                </div>
            </div>
        </div>

        <!-- Revised By 13999 Fixed The Code Structure And Improved Credentials Display-->
        <!-- Site Header -->
        <div class="position-sticky"
            style="background-color:#26648E; top:0; z-index:999;">

            <!-- Title -->
            <div class="row">
                <div class="d-flex justify-content-center text-white">
                    <h4>
                        <i class="fa fa-spin fa-gear"></i>
                        M-RANK ANALYSIS CONTROL SYSTEM
                    </h4>
                </div>
            </div>

            <!-- Navigation + Actions -->
            <div class="row px-2">

                <!-- Left Navigation -->
                <div class="col">
                    <div class="position-absolute bottom-0">

                        <button type="button" class="btn button-rounded-tops me-1" id="open_deki">
                            <i class="fa fa-file-circle-check"></i> DEKI
                        </button>

                        <button type="button" class="btn button-rounded-tops me-1" id="open_mdladdlot1">
                            <i class="fa fa-file-circle-check"></i> QAT
                        </button>

                        <button type="button" class="btn button-rounded-tops me-1" id="open_status">
                            <i class="fa fa-puzzle-piece"></i> QAT WIP
                        </button>

                        <button type="button" class="btn button-rounded-tops me-1" id="open_mdldone">
                            <i class="fa fa-check"></i> Done Lots
                        </button>

                        <button type="button" class="btn button-rounded-tops me-1" id="open_mdlshipping">
                            <i class="fa fa-boxes-packing"></i> Shipping
                        </button>

                        <button type="button" class="btn button-rounded-tops" id="open_mdlShippingUrgent">
                            <i class="fa fa-boxes-packing"></i> SH Priority
                        </button>

                    </div>
                </div>

                <!-- Right Actions -->
                <div class="col">
                    <div class="p-2 hstack justify-content-end gap-2">

                        <button type="button" id="deki-overdue-view" class="btn position-relative d-none" style="background-color:#FFE3B3;color:black;"
                            data-bs-toggle="modal" data-bs-target="#deki-overdue-modal" aria-label="Overdue lots">
                            <i class="fa-regular fa-clock" aria-hidden="true"></i> Overdue
                            <span id="deki-overdue-count" class="position-absolute top-0 end-0 translate-middle-y badge rounded-pill bg-danger d-none" aria-hidden="true" style="min-width:1.5rem;">0</span>
                        </button>

                        <!-- Add Lot -->
                        <button type="button" class="btn edit-btn-deki" style="background-color:#FFE3B3;color:black;" id="open_mdladdlot">
                            <i class="fa-solid fa-plus"></i>
                            Add Lot
                        </button>

                        <!-- Edit Flow -->
                        <button type="button" class="btn" style="background-color:#FFE3B3;color:black;"id="open_mdleditlot">
                            <i class="fa-solid fa-edit"></i>
                            Edit Flow
                        </button>

                        <!-- User Card -->
                        <div class="card shadow-sm border-0 mb-0 bg-body-tertiary rounded-3">
                            <div class="card-body py-3 px-3">

                                <div class="d-flex align-items-center">

                                    <!-- User Avatar -->
                                    <!-- Added By 13999 Used First And Last Name Initials As Profile-->
                                    <!-- Default Pfp Is Profile Icon-->
                                    <div id="user_avatar" class="rounded-circle d-flex align-items-center justify-content-center me-3 fw-bold"
                                        style="width:42px;height:42px;background:#26648E;color:white;font-size:18px;">
                                        <i class="fas fa-user"></i>
                                    </div>
                                    <!-- User Details -->
                                    <div class="me-3" style="line-height:1.2;">
                                        <div class="fw-bold" id="txt_name">
                                            Name
                                        </div>

                                        <div class="small text-secondary">
                                            <span id="txt_empno">Empno</span>
                                            <span class="mx-1">•</span>
                                            <span id="txt_dept">Department</span>
                                        </div>
                                    </div>

                                    <!-- Login / Logout -->
                                    <button type="button" id="btn_show_loginmodal" class="btn btn-sm ms-auto" style="background-color:#26648E;color:white;">
                                        <i class="fas fa-sign-in-alt me-1"></i>
                                        Login
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Site Tabs -->

        <div class="d-flex justify-content-end p-2">
            <div class="form-check form-switch" id="chartSwitchContainer"> <!-- Id Added By 13999 To Hide Chart Switch Button On Pages It Wasn't Needed-->
                <input class="form-check-input" type="checkbox" role="switch" id="flexSwitchCheckDefault" />
                <label class="form-check-label" for="flexSwitchCheckDefault"><b><i class="fa fa-chart-pie"></i>Chart</b> &nbsp;&nbsp;&nbsp;&nbsp;</label>
            </div>
        </div>

        <div class="p-2">
            <%-- deki tab --%>
            <div id="tab_deki">
                <div class="modal fade" id="deki-overdue-modal" tabindex="-1" aria-labelledby="deki-overdue-title" aria-hidden="true">
                    <div class="modal-dialog modal-lg modal-dialog-centered modal-dialog-scrollable">
                        <div class="modal-content">
                            <div class="modal-header" style="background-color:#26648E;color:white;">
                                <h5 class="modal-title" id="deki-overdue-title">Overdue Lots | Device: BD450M2EFJ-H</h5>
                                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                            </div>
                            <div class="modal-body">
                                <div id="deki-overdue-note"
                                    class="d-flex align-items-start gap-3 mb-2 border border-warning-subtle border-start border-4 rounded-end bg-warning-subtle px-3 py-3">
                                    <span class="d-inline-flex align-items-center justify-content-center rounded-circle bg-warning text-dark flex-shrink-0"
                                          style="width: 2.5rem; height: 2.5rem;">
                                        <i class="fa-solid fa-triangle-exclamation" aria-hidden="true"></i>
                                    </span>

                                    <div class="min-w-0">
                                        <p class="fw-semibold mb-1">OS NG / FT NG lead cut residue inspection (80X magnification)</p>
                                        <p class="small text-body-secondary mb-0">
                                            Pending more than 7 days since initial registration.
                                        </p>
                                    </div>
                                </div>
                                <div class="table-responsive border" role="region" aria-labelledby="deki-overdue-title" tabindex="0">
                                    <table class="table table-striped table-hover align-middle mb-0" aria-describedby="deki-overdue-note">
                                        <thead style="--bs-table-bg:#26648E;--bs-table-color:#fff;--bs-table-border-color:#26648E;">
                                            <tr>
                                                <th scope="col" class="text-start">Lot Number</th>
                                                <th scope="col" class="text-start">First Registered</th>
                                                <th scope="col" class="text-start">Location</th>
                                                <th scope="col" class="text-center">Age</th>
                                                <th scope="col" class="text-start">Missing Keep Sampling</th>
                                            </tr>
                                        </thead>
                                        <tbody id="deki-overdue-rows">
                                            <tr><td colspan="5" class="text-center text-body-secondary py-3">Checking overdue lots...</td></tr>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                            <div class="modal-footer">
                                <button type="button" id="deki-overdue-retry" class="btn btn-outline-secondary d-none" onclick="refreshDekiOverdueLots()">Retry</button>
                                <button type="button" class="btn" style="background-color:#4F8FC0;color:white;" data-bs-dismiss="modal">Close</button>
                            </div>
                        </div>
                    </div>
                </div>
                <%--       <div style="padding-bottom: 0.5%">
                    <div class="hstack shadow p-3 bg-body-tertiary rounded card d-inline-block">
                        <button type="button" class="btn" style="background-color: #26648E; color: white" id="open_mdl_deki"><i class="fa-solid fa-plus"></i>Add Lot</button>
                    </div>
                </div>--%>
                <div class="row" style="text-align: center">
                    <div class="col w-75 ">
                        <div class="shadow p-3 bg-body-tertiary rounded card">
                            <div id="filter-container" class="hstack">
                                <select class="  form-select w-25" id="lottype-filter">
                                    <option value="">All Lots</option>
                                    <option value="NORMAL">NORMAL</option>
                                    <option value="MRANK">MRANK</option>
                                </select>
                                &nbsp;&nbsp;
                                <select class="  form-select w-25" id="package-filter">
                                    <option value="">All Packages</option>
                                </select>
                                &nbsp;&nbsp;
                                <select class=" form-select w-25" id="device-filter">
                                    <option value="">All Devices</option>
                                </select>
                                &nbsp;&nbsp;
                                <div class="form-floating position-relative w-25">
                                    <input type="text" class="form-control data-input" id="txt_lotslipqr_search1" name="txt_lotslipqr_search1" placeholder="Use lot slip QCODE" />
                                    <label for="txt_lotslipqr_search1">LotSlip or Chigiri QR</label>
                                    <button type="button" id="clear-search2" class="btn btn-secondary position-absolute top-50 end-0 translate-middle-y" style="border: none; background: transparent; display: none; color: black"><i class="fa fa-xmark"></i></button>
                                </div>
                                <button type="button" id="btnClearDekiFilters" class="btn btn-secondary text-nowrap">
                                    <i class="fa fa-filter-circle-xmark"></i> Clear Filters
                                </button>
                                <div>
                                    <button type="button" onclick="downloadNormalFilteredExcel()" class="btn btn-success text-nowrap">
                                        <i class="fa fa-download"></i>Export to Excel
                                    </button>
                                </div>
                            </div>
                            <table id="mytbl4" class="table hover order-column " style="background-color: #26648E;" cellspacing="0" width="100%">
                                <thead>
                                    <tr>
                                        <th></th>
                                        <th></th>
                                        <th></th>
                                        <th></th>
                                        <th></th>
                                    </tr>
                                </thead>
                            </table>
                        </div>
                    </div>
                    <div class="col w-25 mychart" style="display: none;">
                        <div class="shadow p-3 mb-5 bg-body-tertiary rounded card">
                            <div id="main1" style="width: 500px; height: 720%;"></div>
                        </div>
                    </div>
                </div>
            </div>
            <%-- add lot --%>
            <div id="tab_addlot">
                <div class="row" style="text-align: center">
                    <div class="col w-75">
                        <div class="shadow p-3 mb-5 bg-body-tertiary rounded card overflow-auto" style="height: 95%;"> <!--Added By 13999 Scrollable For When Chart Is Open-->
                            <div id="filter-container1" class="hstack">
                                <select class=" w-25 form-select" id="package-filter1">
                                    <option value="">All Packages</option>
                                </select>
                                &nbsp;&nbsp;
                                 <select class="w-25 form-select" id="device-filter1">
                                     <option value="">All Devices</option>
                                 </select>
                                <select class="w-25 form-select" id="location-filter1">
                                    <option value="">All Location</option>
                                </select>
                                &nbsp;&nbsp;
                                <div class="form-floating position-relative w-25">
                                    <input type="text" class="form-control data-input" id="txt_lotslipqr_search" name="txt_lotslipqr_search" placeholder="Use lot slip QCODE" />
                                    <label for="txt_lotslipqr_search">LotSlip or Chigiri QR</label>
                                    <button type="button" id="clear-search" class="btn btn-secondary position-absolute top-50 end-0 translate-middle-y" style="border: none; background: transparent; display: none; color: black"><i class="fa fa-xmark"></i></button>
                                </div>
                                <button type="button" id="btnClearFilters" class="btn btn-secondary">
                                    <i class="fa fa-filter-circle-xmark"></i> Clear Filters
                                </button>
                                <div>
                                    <button type="button" onclick="downloadFilteredExcel()" class="btn btn-success">
                                        <i class="fa fa-download"></i>Export to Excel
                                    </button>
                                </div>
                            </div>
                            <table id="mytbl" class="table hover order-column " style="background-color: #26648E;" cellspacing="0" width="100%">
                                <thead>
                                    <tr>
                                        <th></th>
                                        <th></th>
                                        <th></th>
                                        <th></th>
                                        <th></th>
                                    </tr>
                                </thead>
                            </table>
                        </div>
                    </div>
                    <div class="col w-25 mychart" style="display: none;">
                        <div class="shadow p-3 mb-5 bg-body-tertiary rounded card">
                            <div id="main" style="width: 500px; height: 720%;"></div>
                        </div>
                    </div>
                </div>
            </div>
            <%-- status --%>
            <div id="tab_statuslot">
                <div class="status-filter-toolbar">
                    <div class="d-flex flex-wrap align-items-center gap-4 bg-body-tertiary rounded px-3 py-2"
                         role="group" aria-label="Flow status legend">
                        <span class="fw-bold">LEGEND:</span>
                        <span class="d-inline-flex align-items-center gap-2 text-nowrap">
                            <i class="fa fa-minus fa-lg" style="color:black;"></i>
                            <strong>Not Required</strong>
                        </span>

                        <span class="text-secondary">|</span>
                        <span class="d-inline-flex align-items-center gap-2 text-nowrap">
                            <i class="fa-solid fa-circle-half-stroke fa-fw" style="color:rgb(237,120,6);"></i>
                            <strong>Pending</strong>
                        </span>

                        <span class="text-secondary">|</span>
                        <span class="d-inline-flex align-items-center gap-2 text-nowrap">
                            <i class="fa-solid fa-circle fa-fw" style="color:darkgreen;"></i>
                            <strong>Flow Done (PASS)</strong>
                        </span>

                        <span class="text-secondary">|</span>
                        <span class="d-inline-flex align-items-center gap-2 text-nowrap">
                            <i class="fa-solid fa-circle fa-fw" style="color:crimson;"></i>
                            <strong>Flow Done (FAIL)</strong>
                        </span>
                    </div>
                    <div class="floor-filter-control">
                        <select class="form-select" id="qat-floor-filter" aria-label="Filter QAT WIP by floor">
                            <option value="">All Floors</option>
                            <option value="1">LSI1-1F</option>
                            <option value="2">LSI1-2F</option>
                            <option value="3">LSI2-1F</option>
                            <option value="4">LSI2-2F</option>
                            <option value="5">LSI2-3F</option>
                            <option value="6">LSI3-1F</option>
                            <option value="7">LSI3-2F</option>
                            <option value="8">LSI3-3F</option>
                            <option value="9">LSI3-4F</option>
                        </select>
                    </div>
                    <button type="button" onclick="downloadQatFilteredExcel()" class="btn btn-success text-nowrap">
                        <i class="fa fa-download"></i>Export to Excel
                    </button>
                </div>
                <div class="shadow p-3 bg-body-tertiary rounded card">
                    <table id="mytbl1" class="table hover order-column " style="background-color: #26648E;" cellspacing="0" width="100%">
                        <thead>
                            <tr>
                                <th></th>
                                <th></th>
                                <th></th>
                                <th></th>
                                <th></th>
                            </tr>
                        </thead>
                    </table>
                </div>
            </div>
            <%-- done lots --%>
            <div id="tab_donelots">
                <div class="status-filter-toolbar">
                    <div class="d-flex flex-wrap align-items-center gap-4 bg-body-tertiary rounded px-3 py-2"
                         role="group" aria-label="Flow status legend">
                        <span class="fw-bold">LEGEND:</span>
                        <span class="d-inline-flex align-items-center gap-2 text-nowrap">
                            <i class="fa fa-minus fa-lg" style="color:black;"></i>
                            <strong>Not Required</strong>
                        </span>

                        <span class="text-secondary">|</span>
                        <span class="d-inline-flex align-items-center gap-2 text-nowrap">
                            <i class="fa-solid fa-circle fa-fw" style="color:darkgreen;"></i>
                            <strong>Flow Done (PASS)</strong>
                        </span>

                        <span class="text-secondary">|</span>
                        <span class="d-inline-flex align-items-center gap-2 text-nowrap">
                            <i class="fa-solid fa-circle fa-fw" style="color:crimson;"></i>
                            <strong>Flow Done (FAIL)</strong>
                        </span>
                    </div>
                    <div class="floor-filter-control">
                        <select class="form-select" id="done-floor-filter" aria-label="Filter done lots by floor">
                            <option value="">All Floors</option>
                            <option value="1">LSI1-1F</option>
                            <option value="2">LSI1-2F</option>
                            <option value="3">LSI2-1F</option>
                            <option value="4">LSI2-2F</option>
                            <option value="5">LSI2-3F</option>
                            <option value="6">LSI3-1F</option>
                            <option value="7">LSI3-2F</option>
                            <option value="8">LSI3-3F</option>
                            <option value="9">LSI3-4F</option>
                        </select>
                    </div>
                </div>
                <div class="shadow p-3 mb-5 bg-body-tertiary rounded card">
                    <table id="mytbl2" class="table hover order-column " style="background-color: #26648E;" cellspacing="0" width="100%">
                        <thead>
                            <tr>
                                <th></th>
                                <th></th>
                                <th></th>
                                <th></th>
                                <th></th>
                            </tr>
                        </thead>
                    </table>
                </div>
            </div>
            <%-- shipping --%>
            <div id="tab_shipping">
                <%-- Shipping floor filter temporarily disabled.
                <div class="d-flex justify-content-end pb-2">
                    <select class="form-select w-25" id="shipping-floor-filter" aria-label="Filter shipping lots by floor">
                        <option value="">All Floors</option>
                        <option value="1">LSI1-1F</option>
                        <option value="2">LSI1-2F</option>
                        <option value="3">LSI2-1F</option>
                        <option value="4">LSI2-2F</option>
                        <option value="5">LSI2-3F</option>
                        <option value="6">LSI3-1F</option>
                        <option value="7">LSI3-2F</option>
                        <option value="8">LSI3-3F</option>
                        <option value="9">LSI3-4F</option>
                    </select>
                </div>
                --%>
                <div class="shadow p-3 mb-5 bg-body-tertiary rounded card">
                    <table id="mytbl3" class="table hover order-column " style="background-color: #26648E;" cellspacing="0" width="100%">
                        <thead>
                            <tr>
                                <th></th>
                                <th></th>
                                <th></th>
                                <th></th>
                                <th></th>
                            </tr>
                        </thead>
                    </table>
                </div>
            </div>
              <%-- shipping urgent lot --%>
           <div id="tab_shippingUrgentLot">
               <%-- Shipping priority floor filter temporarily disabled.
               <div class="d-flex justify-content-end pb-2">
                   <select class="form-select w-25" id="sh-priority-floor-filter" aria-label="Filter shipping priority lots by floor">
                       <option value="">All Floors</option>
                       <option value="1">LSI1-1F</option>
                       <option value="2">LSI1-2F</option>
                       <option value="3">LSI2-1F</option>
                       <option value="4">LSI2-2F</option>
                       <option value="5">LSI2-3F</option>
                       <option value="6">LSI3-1F</option>
                       <option value="7">LSI3-2F</option>
                       <option value="8">LSI3-3F</option>
                       <option value="9">LSI3-4F</option>
                   </select>
               </div>
               --%>
               <div class="shadow p-3 mb-5 bg-body-tertiary rounded card">
                  <button type="button" class="btn edit-btn-deki" style="background-color: #FFE3B3; color: black" id="open_mdlShippingPrio"><i class="fa-solid fa-plus"></i>Add Prio Lot</button>
                   <table id="tblShPrioLot" class="table hover order-column " style="background-color: #26648E;" cellspacing="0" width="100%">
                       <thead>
                           <tr>
                               <th></th>
                               <th></th>
                               <th></th>
                               <th></th>
                               <th></th>
                               <th></th>
                           </tr>
                       </thead>
                   </table>
               </div>
           </div>
        </div>
    </form>

    <script src="../../Scripts/Vendors/jquery/jquery-3.7.1.min.js"></script>
    <script src="../../Scripts/Vendors/popper/popper.min.js"></script>
    <script src="../../Scripts/Vendors/bootstrap/js/bootstrap.bundle.min.js"></script>
    <script src="../../Scripts/Vendors/serializejson/jquery.serializejson.min.js"></script>
    <script src="../../Scripts/Vendors/datatables/datatables.min.js"></script>
    <script src="../../Scripts/Vendors/jquery-confirm/jquery-confirm.js"></script>
    <script src="../../Scripts/Vendors/sweetalert2/sweetalert2.js"></script>
    <script src="../../Scripts/Vendors/fontawesome/js/all.min.js"></script>
    <script src="../../Scripts/Vendors/echarts/echarts.min.js"></script>
        <script src="../../Scripts/Vendors/select2/select2.min.js"></script>

    <%-- <script src="../../Scripts/Vendors/lightbox/lightbox.js"></script>--%>

    <footer style="text-align: center">

        <div class="button-container">
            <button type="button" class="brutalist-button openai button-1" id="creator-credit">
                <div class="openai-logo">
                    <svg height="32" id="svg4152" class="openai-icon" version="1.1" viewBox="0 0 32 32" width="32" xmlns="http://www.w3.org/2000/svg" xmlns:cc="http://creativecommons.org/ns#" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape" xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#" xmlns:sodipodi="http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd" xmlns:svg="http://www.w3.org/2000/svg">
                        <defs id="defs4154" />
                        <g id="layer1">
                            <g id="g5378" transform="matrix(0.9965717,0,0,0.9965717,-236.32047,0.0548529)">
                                <path d="m 251.24414,2.6367188 -0.92969,3.2988281 a 10.420865,10.420865 0 0 0 -4.4082,2.5566406 l -3.33789,-0.8457031 -1.9043,3.2968746 2.40625,2.5 a 10.420865,10.420865 0 0 0 -0.3164,2.501953 10.420865,10.420865 0 0 0 0.33789,2.572266 l -2.42774,2.492188 1.9043,3.296875 3.39844,-0.841797 a 10.420865,10.420865 0 0 0 4.31445,2.486328 l 0.96289,3.412109 3.80664,0 0.98438,-3.40625 a 10.420865,10.420865 0 0 0 4.3457,-2.5 l 3.42969,0.84961 1.90234,-3.296875 L 263.26953,18.5 a 10.420865,10.420865 0 0 0 0.32617,-2.554688 10.420865,10.420865 0 0 0 -0.31054,-2.478515 l 2.42773,-2.523438 -1.90234,-3.2968746 -3.34961,0.8496094 a 10.420865,10.420865 0 0 0 -4.46289,-2.5800782 l -0.94727,-3.2792968 -3.80664,0 z m 1.93164,9.4199222 a 3.8883821,3.8883821 0 0 1 3.88867,3.888671 3.8883821,3.8883821 0 0 1 -3.88867,3.888672 3.8883821,3.8883821 0 0 1 -3.88867,-3.888672 3.8883821,3.8883821 0 0 1 3.88867,-3.888671 z" id="circle4845" style="opacity: 1; fill: none; fill-opacity: 1; stroke: white; stroke-width: 1; stroke-linecap: round; stroke-linejoin: round; stroke-miterlimit: 4; stroke-dasharray: none; stroke-opacity: 1" />
                                <path d="m 253.17561,7.956042 c -4.41214,3.08e-5 -7.98888,3.576787 -7.98891,7.988934 4e-5,4.412131 3.57677,7.988857 7.98891,7.988887 4.41223,1.08e-4 7.9891,-3.576679 7.98914,-7.988887 -3e-5,-4.412255 -3.57691,-7.9890264 -7.98914,-7.988934 z" id="path4891" style="opacity: 1; fill: none; fill-opacity: 1; stroke: white; stroke-width: 1; stroke-linecap: round; stroke-linejoin: round; stroke-miterlimit: 4; stroke-dasharray: none; stroke-opacity: 1" />
                            </g>
                        </g></svg>
                </div>
                <div class="button-text">
                    <span>Created By: Vincent</span>
                    <span>LSI PES <i class="fa fa-copyright"></i><%: DateTime.Now.Year %></span>
                </div>
            </button>
        </div>
        <div>&nbsp;</div>
    </footer>
    <script src="../../Scripts/Index/index.js?v=20261210b"></script>
    <script src="../../Scripts/Index/ui-helpers.js?v=20261210c"></script>
    <script src="../../Scripts/Index/page-events.js?v=20261208a"></script>
    <script src="../../Scripts/Index/lot-details.js?v=20261208b"></script>
    <script src="../../Scripts/Index/lot-form-events.js?v=20261208b"></script>
    <script src="../../Scripts/Index/session.js?v=20261209g"></script>
    <script src="../../Scripts/Index/lot-actions.js?v=20261210d"></script>
    <script src="../../Scripts/Index/exports.js?v=20261210e"></script>
    <script src="../../Scripts/Index/lot-tables.js?v=20261210c"></script>
    <script src="../../Scripts/Index/status-tables.js?v=20261210b"></script>
    <script src="../../Scripts/Index/analysis-edit.js?v=20261208b"></script>
    <script src="../../Scripts/Index/analysis-save.js?v=20261207b"></script>
</body>
</html>