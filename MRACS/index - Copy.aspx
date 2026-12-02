<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="index.aspx.cs" Inherits="MRACS.index" EnableSessionState="True" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml" data-bs-theme="light">
<head runat="server">
    <title></title>


    <link href="downloaded_scripts/bootstrap-5.3.3-dist/css/bootstrap.css" rel="stylesheet" />
    <link href="downloaded_scripts/bootstrap-5.3.3-dist/css/bootstrap.min.css" rel="stylesheet" />

    <link href="downloaded_scripts/datatables.min.css" rel="stylesheet" />
    <link href="downloaded_scripts/jquery-confirm.css" rel="stylesheet" />
    <link href="downloaded_scripts/fontawesome/css/all.css" rel="stylesheet" />
    <link href="downloaded_scripts/fontawesome/css/all.min.css" rel="stylesheet" />


    <link href="downloaded_scripts/lightbox.css" rel="stylesheet" />
    <link href="downloaded_scripts/select2.min.css" rel="stylesheet" />

    <style>
        /* Custom CSS to show the submenu on hover */
        .dropdown-submenu {
            position: relative;
        }

            .dropdown-submenu .dropdown-menu {
                display: none;
                top: 0;
                left: 100%;
                margin-top: -1px;
            }

            .dropdown-submenu:hover .dropdown-menu {
                display: block;
            }


        .radio-container {
            display: inline-flex;
            flex-direction: column;
            align-items: flex-start;
            margin: 0 auto;
        }

        @keyframes blink {
            0% {
                opacity: 1;
            }

            50% {
                opacity: 0.5;
            }

            100% {
                opacity: 1;
            }
        }

        .blinking {
            animation: blink 0.8s infinite;
        }

        /* Customize the lightbox modal */
        .lightboxOverlay {
            background-color: rgba(0, 0, 0, 0.8);
        }

        .lightbox {
            border-radius: 8px;
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.5);
        }

            .lightbox .lb-close {
                background: #fff;
                border-radius: 50%;
                padding: 5px;
                right: 15px;
                top: 15px;
                width: 30px;
                height: 30px;
            }

        .single-line {
            white-space: nowrap;
        }

        .position-sticky {
            position: -webkit-sticky !important;
            position: sticky !important;
        }

        td {
            white-space: nowrap;
            text-align: center;
        }

        th {
            white-space: nowrap;
            text-align: center;
        }
    </style>
</head>

<body style="background-color: #9ec2e6">
    <style>
        .overlay {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: #9EC2E6;
            display: flex;
            justify-content: center;
            align-items: center;
            z-index: 9999;
        }
    </style>
    <div class="overlay" id="loading_spinner">
        <div class="fas fa-circle-notch fa-spin spinner" style="font-size: 500%; color: white"></div>
        <%--<img src="loading_12.gif"/>--%>
    </div>


    <form id="form1" runat="server">

        <!-- Modal Login-->
        <div class="modal fade modal-dialog-scrollable" id="staticBackdrop" data-bs-backdrop="static" data-bs-keyboard="false" tabindex="-1" aria-labelledby="staticBackdropLabel" aria-hidden="true">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header" style="background-color: #26648E; color: white">
                        <h1 class="modal-title fs-5" id="staticBackdropLabel">Sign In</h1>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <form id="loginForm">
                            <div class="form-group">
                                <div class="form-floating">
                                    <input type="text" class="form-control" id="username" placeholder="ex. 12345" />
                                    <label for="username"><i class="fa fa-user"></i>&nbsp;Employee Number</label>
                                </div>

                                <%--  <label for="username"></label>
                            <input type="text" class="form-control" id="username" placeholder="Employee No." />--%>
                            </div>
                            <br />
                            <div class="form-group">
                                <div class="form-floating">
                                    <input type="password" class="form-control" id="password" placeholder="" />
                                    <label for="password"><i class="fa fa-key"></i>&nbsp;Password</label>
                                </div>


                                <%--<label for="password">Password</label>
                            <input type="password" class="form-control" id="password" placeholder="Password"/>--%>
                            </div>

                        </form>
                    </div>
                    <div class="modal-footer" style="background-color: #26648E; color: white">
                        <button type="button" class="btn" style="background-color: #4F8FC0; color: white" data-bs-dismiss="modal"><i class="fa fa-close"></i>Close</button>
                        <div class="vr"></div>
                        <button type="button" class="btn" style="background-color: #FFE3B3; color: black" id="btn_login"><i class="fa fa-right-to-bracket"></i>Login</button>
                    </div>
                </div>
            </div>
        </div>

        <!-- Modal Add lot-->
        <div class="modal fade modal-dialog-centered-scrollable modal-lg" id="mdl_addlotlbl" data-bs-backdrop="static" data-bs-keyboard="false" tabindex="-1" aria-labelledby="addlotlbl" aria-hidden="true">
            <div class="modal-dialog">
                <div class="modal-content">


                    <div class="modal-header" style="background-color: #26648E; color: white">
                        <h1 class="modal-title fs-5" id="addlotlbl">Add Lot</h1>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <form id="frm_addlot">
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
                                                            <input type="radio" id="lotType1" name="lotType" value="1">
                                                            <label for="lotType1">NORMAL</label>
                                                        </div>

                                                        <div>
                                                            <input type="radio" id="lotType2" name="lotType" value="2">
                                                            <label for="lotType2">MRANK</label>
                                                        </div>
                                                    </div>
                                                </div>

                                                <div class="col p-1" style="text-align: center">
                                                    <h6>WITH FEEDBACK?</h6>
                                                    <div id="txt_fb" class="radio-container">
                                                        <div>
                                                            <input type="radio" id="fb1" name="feedback" value="1">
                                                            <label for="fb1">NO</label>
                                                        </div>

                                                        <div>
                                                            <input type="radio" id="fb2" name="feedback" value="2">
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
                                                        <input type="text" class="form-control data-input" readonly id="txt_pkg" name="txt_pkg" placeholder="" />
                                                        <label for="txt_pkg">Package</label>
                                                    </div>
                                                </div>
                                                <div class=" col p-1">
                                                    <div class="form-floating">
                                                        <input type="text" class="form-control data-input" readonly id="txt_device" name="txt_device" placeholder="" />
                                                        <label for="txt_device">Device</label>
                                                    </div>
                                                </div>

                                                <div class=" col p-1">
                                                    <div class="form-floating">
                                                        <input type="text" class="form-control data-input" readonly id="txt_lotno" name="txt_lotno" placeholder="" />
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
                                                    </select>F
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

                                                    <img id="png_imgUpload_28" src="default.png" alt="Double-click to upload" style="cursor: pointer; width: auto; height: 150px;" />
                                                </div>
                                            </div>

                                            <div class="col p-1">
                                                <div class="shadow-sm p-1 mb-2 bg-body-tertiary rounded card">
                                                    <div class="text-center"><b>PICTURE 2</b></div>
                                                    <hr />
                                                    <img id="png_imgUpload_29" src="default.png" alt="Double-click to upload" style="cursor: pointer; width: auto; height: 150px;" />
                                                </div>
                                            </div>
                                        </div>

                                    </div>

                                </div>

                                <asp:FileUpload ID="fileInput28" multiple accept="image/*" runat="server" Style="display: none" />
                                <asp:FileUpload ID="fileInput29" multiple accept="image/*" runat="server" Style="display: none" />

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
                        </form>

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
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header" style="background-color: #26648E; color: white">
                        <h1 class="modal-title fs-5" id="mdl_editpinashilbl">Edit PNASH NG</h1>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <form id="frm_editpinashi">
                            <div class="pinashi_container">
                                <div class="row">
                                    <div class="col-md-5">
                                        <div class="p-1">
                                            <div class="form-floating">
                                                <input type="text" class="form-control data-input" id="txt_png_lotnumber" name="txt_png_lotnumber" readonly placeholder="ex. 123" value="0" />
                                                <label for="txt_png_lotnumber">Lotnumber</label>
                                            </div>
                                        </div>
                                        <div id="pnash_deki_user">
                                            <div class="p-1">
                                                <div class="form-floating">
                                                    <input type="number" class="form-control data-input" id="txt_png_actqty" name="txt_png_actqty" placeholder="ex. 123" value="0" />
                                                    <label for="txt_png_actqty">Pnashi NG Actual Qty.</label>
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
                                            <div class="p-1">
                                                <div class="form-floating">
                                                    <input type="number" class="form-control data-input" id="txt_png_good" name="txt_png_good" placeholder="ex. 123" value="0" />
                                                    <label for="txt_png_good">Good</label>
                                                </div>
                                            </div>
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

                                                        <img id="png_imgUpload_1" src="default.png" alt="Double-click to upload" style="cursor: pointer; width: 250px; height: 150px;" />
                                                    </div>
                                                </div>

                                                <div class="p-2">
                                                    <div class="shadow p-3 mb-1 bg-body-tertiary rounded card" id="img2">
                                                        <div class="text-center"><b>XRAY EVIDENCE</b></div>
                                                        <hr />
                                                        <img id="png_imgUpload_2" src="default.png" alt="Double-click to upload" style="cursor: pointer; width: 250px; height: 150px;" />
                                                    </div>
                                                </div>
                                            </div>

                                            <div class="hstack">
                                                <div class="p-2">
                                                    <div class="shadow p-3 mb-1 bg-body-tertiary rounded card" id="img3">
                                                        <div class="text-center"><b>SAT EVIDENCE</b></div>
                                                        <hr />
                                                        <img id="png_imgUpload_3" src="default.png" alt="Double-click to upload" style="cursor: pointer; width: 250px; height: 150px;" />
                                                    </div>
                                                </div>

                                                <div class="p-2">
                                                    <div class="shadow p-3 mb-1 bg-body-tertiary rounded card" id="img4">
                                                        <div class="text-center"><b>DECAP EVIDENCE</b></div>
                                                        <hr />
                                                        <img id="png_imgUpload_4" src="default.png" alt="Double-click to upload" style="cursor: pointer; width: 250px; height: 150px;" />
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="hstack">
                                                <div class="p-2">
                                                    <div class="shadow p-3 mb-1 bg-body-tertiary rounded card" id="img5">
                                                        <div class="text-center"><b>2ND BOND INSPECTION</b></div>
                                                        <hr />
                                                        <img id="png_imgUpload_5" src="default.png" alt="Double-click to upload" style="cursor: pointer; width: 250px; height: 150px;" />
                                                    </div>
                                                </div>

                                                <div class="p-2">
                                                    <div class="shadow p-3 mb-1 bg-body-tertiary rounded card" id="img6">
                                                        <div class="text-center"><b>2ND BOND INSPECTION</b></div>
                                                        <hr />
                                                        <img id="png_imgUpload_6" src="default.png" alt="Double-click to upload" style="cursor: pointer; width: 250px; height: 150px;" />
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </div>

                                </div>



                            </div>

                        </form>
                        <asp:FileUpload ID="fileInput1" multiple accept="image/*" runat="server" Style="display: none" />
                        <asp:FileUpload ID="fileInput2" multiple accept="image/*" runat="server" Style="display: none" />
                        <asp:FileUpload ID="fileInput3" multiple accept="image/*" runat="server" Style="display: none" />
                        <asp:FileUpload ID="fileInput4" multiple accept="image/*" runat="server" Style="display: none" />
                        <asp:FileUpload ID="fileInput5" multiple accept="image/*" runat="server" Style="display: none" />
                        <asp:FileUpload ID="fileInput6" multiple accept="image/*" runat="server" Style="display: none" />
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
        <div class="modal fade modal-dialog-centered-scrollable modal-lg" id="mdl_editlotlbl" data-bs-backdrop="static" data-bs-keyboard="false" tabindex="-1" aria-labelledby="addlotlbl" aria-hidden="true">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header" style="background-color: #26648E; color: white">
                        <h1 class="modal-title fs-5" id="editlotlbl">Edit Lot</h1>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <form id="frm_editlot">
                            <h1 class="fs-5">Lot info</h1>
                            <br />
                            <div class="addlot_container">
                                <div class="vstack gap-3 align-content-center">
                                    <div class="hstack gap-3">

                                        <%--<div class="p-1"><input type="text" class="form-control data-input" readonly id="txt_device" name="txt_device" placeholder="Device"/></div>--%>
                                    </div>
                                    <div class="hstack gap-3">
                                        <div class="p-1">
                                            <div class="form-floating position-relative">
                                                <input type="text" class="form-control data-input" id="txt_lotno_edit" name="txt_lotno" placeholder="Use lot slip QCODE">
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
                        </form>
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
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header" style="background-color: #26648E; color: white">
                        <h1 class="modal-title fs-5" id="edit_qty_lbl">Lot Quantity</h1>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <form id="frm_edit_qty">
                            <h1 class="fs-5"></h1>
                            <br />
                            <div class="add_qty_container">
                                <div class="vstack gap-3 align-content-center">
                                    <div class="hstack gap-3">

                                        <%--<div class="p-1"><input type="text" class="form-control data-input" readonly id="txt_device" name="txt_device" placeholder="Device"/></div>--%>
                                    </div>
                                    <div class="hstack gap-3">
                                        <div class="p-1">
                                            <div class="form-floating">
                                                <input type="text" class="form-control data-input" id="txt_lotno_qty" name="txt_lotno_qty" readonly placeholder="" maxlength="10" />
                                                <label for="txt_lotno">Lot Number</label>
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
                        </form>

                    </div>




                    <div class="modal-footer" style="background-color: #26648E; color: white">
                        <button type="button" class="btn" style="background-color: #4F8FC0; color: white" data-bs-dismiss="modal" id="btn_close_qty">Close</button>
                        <div class="vr"></div>
                        <button type="button" class="btn" style="background-color: #FFE3B3; color: black" id="btn_qty_lot">Save</button>
                    </div>
                </div>
            </div>
        </div>

        <!-- Site header -->
        <div style="background-color: #26648E; top: 0px; z-index: 999" class="position-sticky">
            <div class="row">

                <div class=" d-flex align-content-center justify-content-center text-white">
                    <h4><i class="fa fa-spin fa-gear"></i>M-RANK ANALYSIS CONTROL SYSTEM</h4>
                </div>


            </div>
            <style>
                .button-rounded-tops {
                    border-top-left-radius: 20px;
                    border-top-right-radius: 20px;
                    border-bottom-left-radius: 0px;
                    border-bottom-right-radius: 0px;
                    font-weight: bold;
                    font-size: medium;
                    color: white;
                    width: 150px;
                    border: 0px;
                    background-color: #4F8FC0;
                }

                    .button-rounded-tops.active {
                        background-color: #9ec2e6;
                    }

                    .button-rounded-tops:hover {
                        background-color: #c5d9ed;
                    }
            </style>
            <div class="row" style="padding-left: 10px; padding-right: 10px">

                <div class="col ">
                    <div class=" position-absolute bottom-0">
                        <button type="button" class="btn button-rounded-tops" id="open_deki"><i class="fa fa-file-circle-check"></i>&nbsp;DEKI&nbsp;</button>&nbsp;
       <button type="button" class="btn button-rounded-tops" id="open_mdladdlot1"><i class="fa fa-file-circle-check"></i>&nbsp;QAT&nbsp;</button>&nbsp;
       <button type="button" class="btn button-rounded-tops" id="open_status"><i class="fa fa-puzzle-piece"></i>&nbsp;QAT Status&nbsp;</button>&nbsp;
       <button type="button" class="btn button-rounded-tops" id="open_mdldone"><i class="fa fa-check"></i>&nbsp;Done Lots&nbsp;</button>&nbsp;
       <button type="button" class="btn button-rounded-tops" id="open_mdlshipping"><i class="fa fa-boxes-packing"></i>&nbsp;Shipping&nbsp;</button>&nbsp;
                    </div>
                    <%--<div> <button type="button" class="btn" style="background-color:#4F8FC0"  id="open_status"><i class="fa fa-bar-chart"></i>&nbsp;Lot Status&nbsp;</button></div>--%>
                </div>

                <div class="col">
                    <div class="p-2 hstack align-items-center justify-content-end">



                        <div class="">
                            <button type="button" class="btn edit-btn-deki" style="background-color: #FFE3B3; color: black" id="open_mdladdlot"><i class="fa-solid fa-plus"></i>Add Lot</button>
                        </div>
                        &nbsp;
     <div class="">
         <button type="button" class="btn" style="background-color: #FFE3B3; color: black" id="open_mdleditlot"><i class="fa-solid fa-edit"></i>Edit Flow</button>
     </div>
                        &nbsp;

     <div class="card shadow p-0 mb-0 bg-body-tertiary rounded">
         <div class="card-body hstack align-items-center" style="white-space: nowrap">
             <h6 class="card-text p-0">User:&nbsp;</h6>
             <h6 class="card-text p-0" id="txt_empno">Empno</h6>
             <h6>,&nbsp;</h6>
             <h6 class="card-text p-0" id="txt_name">Name</h6>
             <h6>,&nbsp;</h6>
             <h6 class="card-text p-0" id="txt_dept">Department</h6>
             &nbsp;
    <div class="p-0">
        <button type="button" class="btn" style="background-color: #26648E; color: white" id="btn_show_loginmodal">Login</button>
    </div>





         </div>
     </div>
                    </div>
                </div>

            </div>


        </div>

        <!-- Site Tabs -->

        <div class="d-flex justify-content-end p-2">
            <div class="form-check form-switch">
                <input class="form-check-input" type="checkbox" role="switch" id="flexSwitchCheckDefault">
                <label class="form-check-label" for="flexSwitchCheckDefault"><b><i class="fa fa-chart-pie"></i>Chart</b> &nbsp;&nbsp;&nbsp;&nbsp;</label>
            </div>
        </div>


        <div class="p-2">
            <%-- deki tab --%>
            <div id="tab_deki">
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
                                    <input type="text" class="form-control data-input" id="txt_lotslipqr_search1" name="txt_lotslipqr_search1" placeholder="Use lot slip QCODE">
                                    <label for="txt_lotslipqr_search1">LotSlip or Chigiri QR</label>
                                    <button type="button" id="clear-search2" class="btn btn-secondary position-absolute top-50 end-0 translate-middle-y" style="border: none; background: transparent; display: none; color: black"><i class="fa fa-xmark"></i></button>
                                </div>
                            </div>
                            <table id="mytbl4" class="table table-responsive hover order-column " style="background-color: #26648E; height: 80%" cellspacing="0" width="100%">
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
                        <div class="shadow p-3 mb-5 bg-body-tertiary rounded card" style="height: 95%;">
                            <div id="filter-container1" class="hstack">
                                <select class=" w-25 form-select" id="package-filter1">
                                    <option value="">All Packages</option>
                                </select>
                                &nbsp;&nbsp;
                                 <select class="w-25 form-select" id="device-filter1">
                                     <option value="">All Devices</option>
                                 </select>
                                &nbsp;&nbsp;
                                <div class="form-floating position-relative w-25">
                                    <input type="text" class="form-control data-input" id="txt_lotslipqr_search" name="txt_lotslipqr_search" placeholder="Use lot slip QCODE">
                                    <label for="txt_lotslipqr_search">LotSlip or Chigiri QR</label>
                                    <button type="button" id="clear-search" class="btn btn-secondary position-absolute top-50 end-0 translate-middle-y" style="border: none; background: transparent; display: none; color: black"><i class="fa fa-xmark"></i></button>
                                </div>
                            </div>
                            <table id="mytbl" class="table table-responsive hover order-column " style="background-color: #26648E;" cellspacing="0" width="100%">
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
                <div style="padding-bottom: 0.5%">
                    <div class="hstack shadow p-3 bg-body-tertiary rounded card d-inline-block">
                        <div class="fs-5"><b>Legend:</b></div>
                        <div class="hstack" style="font-size: 120%">
                            <div><i class="fa fa-minus"></i><b>Not required</b></div>
                            &nbsp;&nbsp;&nbsp;&nbsp;
                         <div><i class="fa-solid fa-circle-half-stroke" style="color: rgb(237, 120, 6);"></i><b>Pending</b></div>
                            &nbsp;&nbsp;&nbsp;&nbsp;
                         <div><i class="fa-solid fa-circle" style="color: darkgreen;"></i><b>Flow Done(PASS)</b>&nbsp;&nbsp;&nbsp;&nbsp;</div>
                            <div><i class="fa-solid fa-circle" style="color: crimson;"></i><b>Flow Done(FAIL)</b></div>
                        </div>
                    </div>
                </div>
                <div class="shadow p-3 bg-body-tertiary rounded card">
                    <table id="mytbl1" class="table table-responsive hover order-column " style="background-color: #26648E; height: 80%" cellspacing="0" width="100%">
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
                <div style="padding-bottom: 0.5%">
                    <div class="hstack shadow p-3 bg-body-tertiary rounded card d-inline-block">
                        <div class="fs-5"><b>Legend:</b></div>
                        <div class="hstack" style="font-size: 120%">
                            <div><i class="fa fa-minus"></i><b>Not required</b></div>
                            &nbsp;&nbsp;&nbsp;&nbsp;
                        <%-- <div><i class="fa-solid fa-circle-half-stroke" style="color: rgb(237, 120, 6);"></i><b> Pending</b></div>&nbsp;&nbsp;&nbsp;&nbsp;--%>
                            <div><i class="fa-solid fa-circle" style="color: darkgreen;"></i><b>Flow Done(PASS)</b>&nbsp;&nbsp;&nbsp;&nbsp;</div>
                            <div><i class="fa-solid fa-circle" style="color: crimson;"></i><b>Flow Done(FAIL)</b></div>
                        </div>
                    </div>
                </div>
                <div class="shadow p-3 mb-5 bg-body-tertiary rounded card">
                    <table id="mytbl2" class="table table-responsive hover order-column " style="background-color: #26648E; height: 80%" cellspacing="0" width="100%">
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
                <div class="shadow p-3 mb-5 bg-body-tertiary rounded card">
                    <table id="mytbl3" class="table table-responsive hover order-column " style="background-color: #26648E; height: 80%" cellspacing="0" width="100%">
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

        </div>
    </form>



    <script src="downloaded_scripts/jquery-3.7.1.min.js"></script>


    <script src="downloaded_scripts/popper.min.js"></script>
    <script src="downloaded_scripts/bootstrap-5.3.3-dist/js/bootstrap.js"></script>
    <script src="downloaded_scripts/bootstrap-5.3.3-dist/js/bootstrap.min.js"></script>
    <script src="downloaded_scripts/bootstrap-5.3.3-dist/js/bootstrap.bundle.min.js"></script>
    <script src="downloaded_scripts/marioizquierdo-jquery.serializeJSON-62c1f45/jquery.serializejson.min.js"></script>
    <script src="downloaded_scripts/datatables.min.js"></script>
    <script src="downloaded_scripts/jquery-confirm.js"></script>
    <%--<script src="index.js"></script>--%>
    <script src="downloaded_scripts/sweetalert2.js"></script>
    <script src="downloaded_scripts/fontawesome/js/all.js"></script>
    <script src="downloaded_scripts/fontawesome/js/all.min.js"></script>
    <script src="downloaded_scripts/echarts.min.js"></script>
    <script src="main_scripts.js"></script>
    <script src="downloaded_scripts/select2.min.js"></script>

    <%-- <script src="downloaded_scripts/lightbox.js"></script>--%>



    <style>
        /* From Uiverse.io by 0xnihilism */
        .button-container {
            display: flex;
            justify-content: center;
            gap: 20px;
        }

        /* Common styles for both buttons */
        .brutalist-button {
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            width: 142px;
            height: 142px;
            color: #e5dede;
            font-weight: bold;
            text-decoration: none;
            position: relative;
            cursor: pointer;
            overflow: hidden;
            transition: all 0.3s cubic-bezier(0.25, 0.8, 0.25, 1);
        }

        /* Styles for the first button */
        .button-1 {
            background-color: #26648E;
            border: 3px solid white;
            border-radius: 12px;
            box-shadow: 4px 4px 1px #000000;
        }

            .button-1:hover {
                background-color: #26648E;
                border-color: white;
                transform: translate(-6px, -6px) rotate(1deg);
                box-shadow: 10px 10px 0 #000000, 15px 15px 20px rgba(64, 164, 122, 0.2);
            }

            .button-1::before,
            .button-1::after {
                content: "";
                position: absolute;
                top: 0;
                width: 100%;
                height: 100%;
                background: linear-gradient( 90deg, transparent, rgba(255, 255, 255, 0.1), transparent );
                transition: 0.6s;
            }

            .button-1::before {
                left: -100%;
            }

            .button-1::after {
                left: 100%;
            }

            .button-1:hover::before {
                animation: swipeRight 1.5s infinite;
            }

            .button-1:hover::after {
                animation: swipeLeft 1.5s infinite;
            }

        @keyframes swipeRight {
            100% {
                transform: translateX(200%) skew(-45deg);
            }
        }

        @keyframes swipeLeft {
            100% {
                transform: translateX(-200%) skew(-45deg);
            }
        }

        /* Hover effects */
        .brutalist-button:hover .openai-logo {
            transform: translateY(-10px);
        }

        .brutalist-button:hover .openai-icon {
            width: 40px;
            height: 40px;
        }

        .bruta.brutalist-button:hover .openai-text {
            opacity: 1;
            max-height: 60px;
            margin-top: 8px;
        }


        .openai-logo {
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            transition: all 0.3s cubic-bezier(0.25, 0.8, 0.25, 1);
            z-index: 3;
        }

        .openai-icon {
            width: 64px;
            height: 64px;
            transition: all 0.3s cubic-bezier(0.25, 0.8, 0.25, 1);
        }

        .openai-text {
            font-size: 24px;
            letter-spacing: 0.5px;
            transition: all 0.3s cubic-bezier(0.25, 0.8, 0.25, 1);
            opacity: 0;
            max-height: 0;
            overflow: hidden;
        }

        .button-text {
            display: flex;
            flex-direction: column;
            align-items: center;
            line-height: 1.2;
            text-align: center;
            opacity: 0;
            max-height: 0;
            overflow: hidden;
            transition: all 0.3s cubic-bezier(0.25, 0.8, 0.25, 1);
            z-index: 3;
        }

            .button-text span:first-child {
                font-size: 12px;
                font-weight: normal;
            }

            .button-text span:last-child {
                font-size: 16px;
            }

        /* Hover effects */
        .brutalist-button:hover .openai-logo {
            transform: translateY(-10px);
        }

        .brutalist-button:hover .openai-icon {
            width: 40px;
            height: 40px;
        }

        .brutalist-button:hover .button-text,
        .brutalist-button:hover .openai-text {
            opacity: 1;
            max-height: 60px;
            margin-top: 8px;
        }

        /* Animation for the logo */
        @keyframes spin-and-zoom {
            0% {
                transform: rotate(0deg) scale(1);
            }

            50% {
                transform: rotate(180deg) scale(1.1);
            }

            100% {
                transform: rotate(360deg) scale(1);
            }
        }

        .brutalist-button:hover .openai-icon {
            animation: spin-and-zoom 4s cubic-bezier(0.25, 0.8, 0.25, 1) infinite;
        }

        .brutalist-button:hover .openai-text {
            text-shadow: 2px 2px 4px rgba(0, 0, 0, 0.3);
        }

        .brutalist-button:active .openai-icon,
        .brutalist-button:active .openai-text,
        .brutalist-button:active .button-text {
            transform: scale(0.95);
        }
    </style>

    <footer style="text-align: center">

        <div class="button-container">
            <button class="brutalist-button openai button-1" id="btn-game">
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
</body>

</html>
<style>
    .select2-container {
        z-index: 999; /* Bootstrap modal z-index is 1050 */
    }
</style>
<script>

    //get_dropdown_data_floor();


    var baseurl = window.location.origin;

    var empno;
    var fname;
    var lname;
    var process;
    var department;

    //lot data
    var lotqr;
    var pkg;
    var device;
    var lotno;

    var current_modal;
    var current_lotno;


    var p_deki;
    var p_xray;
    var p_sat;
    var p_decap;
    var osng_deki;
    var osng_xray;
    var osng_sat;
    var osng_decap;
    var fta1_deki;
    var fta1_sat;
    var fta1_decap;
    var fta2_deki;
    var fta2_sat;
    var fta2_decap;
    var fta3_deki;
    var fta3_sat;
    var fta3_decap;
    var fta4_deki;
    var fta4_sat;
    var fta4_decap;
    var fta5_deki;
    var fta5_sat;
    var fta5_decap;
    var tp_deki;
    var tp_sat;
    var tp_deki1;
    var tp_m_sat;





    $(document).ready(function () {

        $('#btn-game').click(function () {
            //window.location.href = "test.aspx";//
            window.location.href = "test1.aspx";

        });
        // Check session storage for toggle state
        if (sessionStorage.getItem("toggleState") === "hidden") {
            $(".mychart").hide();
            $("#flexSwitchCheckDefault").prop("checked", false);
        } else {
            $("#flexSwitchCheckDefault").prop("checked", true);
        }

        $("#flexSwitchCheckDefault").change(function () {
            $(".mychart").toggle();
            var toggleState = $(".mychart").is(":visible") ? "visible" : "hidden";
            sessionStorage.setItem("toggleState", toggleState);

            // Update the session state on the server
            $.ajax({
                type: "POST",
                async: false,
                url: "index.aspx/UpdateToggleState",
                data: JSON.stringify({ state: toggleState }),
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {

                }
            });
        });
    });


    function setHiddenInput(checkbox) {

        if (checkbox.attr('id') === 'flexSwitchCheckDefault') {
            return; // Skip processing for #flexSwitchCheckDefault
        }

        var target = checkbox.data('target');
        if (target) {
            var hiddenInputId = target.substring(1); // Remove the '#' from the data-target value
            var hiddenInput = $('#' + hiddenInputId);
            hiddenInput.val(checkbox.is(':checked') ? 'true' : 'false');

        } else {
            console.error('data-target attribute is missing or undefined');
        }
    }

    function validateForm() {
        // Clear all validation classes

        $('.form-check-input').each(function () {
            setHiddenInput($(this));
        });


        clearValidationClasses();

        var option1 = $('#option1').is(':checked');
        var option2 = $('#option2').is(':checked');

        var isValid = true;

        if (option1) {
            // Array of specific element IDs to validate
            var elementIds = [
                '#txt_lotslipqr',
                '#txt_pkg',
                '#txt_device',
                '#txt_deki_inspector',
                '#txt_lotno',
                '#keepsample-select',
                '#txt_deki_ks_qty',
                '#txt_deki_pn',
                '#txt_deki_n',
                //'#txt_deki_remarks',
                '#process-select',
                '#location-select',

            ];

            // Validate each element by ID
            elementIds.forEach(function (id) {
                var element = $(id);
                if (element.length && !validateElement(element)) {
                    isValid = false;
                }
            });
        } else if (option2) {
            // Validate all visible elements in the form
            var elementIds = [
                '#txt_lotslipqr',
                '#txt_pkg',
                '#txt_device',
                '#txt_deki_inspector',
                '#txt_lotno',
                '#keepsample-select',
                '#txt_deki_ks_qty',
                '#txt_deki_pn',
                '#txt_deki_n',
                //'#txt_deki_remarks',
                '#defect-select',
                '#txt_deki_defect_details',
                '#feedback-select',
                '#rankmode-select',
                '#feedbackprocess-select',
                '#floor-select',
                '#txt_deki_cavity',
                '#issued-select',
                //'#txt_deki_tr',
                '#process-select',
                '#location-select',
                '#defecttype-select'
            ];

            if (defectSelect && defectSelect.value === "") {
                defectSelect.value = "N/A";
            }

            elementIds.forEach(function (id) {
                var element = $(id);
                if (element.length === 0) {
                    console.error(`Element with id ${id} not found`);
                    isValid = false;
                } else if (!validateElement(element)) {
                    isValid = false;
                }
            });
        }

        if (isValid) {
            save_data();
        }
    }

    function clearValidationClasses() {
        $('#frm_addlot').find('input, select, textarea').each(function () {

            $(this).removeClass('is-valid is-invalid');
        });
    }

    function validateElement(element) {
        var value = element.val();
        if (value === null || value.trim() === "") {
            element.addClass('is-invalid').removeClass('is-valid');
            return false;
        } else {
            element.addClass('is-valid').removeClass('is-invalid');
            return true;
        }
    }

    function save_data() {
        // Your save data logic here
        /*alert("FORM COMPLETLY FILLED!");*/
        clearValidationClasses();
    }

    function clear_checkbox() {
        $('.form-check-input').prop('checked', false);
    }

    function load_spinner() {
        $('#loading_spinner').removeClass('visually-hidden');
    }

    function unload_spinner() {
        $('#loading_spinner').addClass('visually-hidden');
    }

    function view_pnashi_data(lotno_param, keepsample_param, flow_param) {
        load_spinner();
        $.ajax({
            type: "POST",
            url: 'GeneratePdf.aspx/GeneratePdfFromTemplate', // URL of the WebMethod
            data: JSON.stringify({
                lotno: lotno_param,
                keepsample: keepsample_param,
                flow: flow_param
            }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                unload_spinner();
                // Construct the file name using the lotno and flow variables
                var fileName = response.d;
                // Redirect to download the generated PDF

                window.open(fileName, '_blank');
            },
            error: function (xhr, status, error) {
                console.error("An error occurred while generating the PDF: " + error);
                Swal.fire({
                    icon: "error",
                    title: "Error occurred",
                    text: error,
                });
            }
        });
    }

    function load_chart() {
        $.ajax({
            type: "POST",
            async: false,
            url: "index.aspx/GetChartData",
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                // Log the response for inspection
                var pieData = response.d;  // Extract data from response

                // Initialize ECharts instance
                var myChart = echarts.init(document.getElementById('main'));

                // Prepare the data in the format expected by ECharts
                // Create a new array to format the labels and values
                var formattedData = pieData.map(item => {
                    return {
                        name: item.name,
                        value: item.value
                    };
                });

                // Define chart options for the pie chart
                var option = {
                    title: {
                        //text: 'Lot Status Summary Ongoing',
                        //left: 'center',

                    },
                    tooltip: {
                        trigger: 'item',
                        formatter: '{b}: {c} ({d}%)'  // Format for displaying name, value, and percentage
                    },
                    legend: {
                        orient: 'horizontal',
                        left: 'left'
                    },
                    series: [{
                        name: 'Categories',
                        type: 'pie',
                        radius: '40%',
                        data: formattedData,  // Use the formatted data
                        emphasis: {
                            itemStyle: {
                                shadowBlur: 10,
                                shadowOffsetX: 0,
                                shadowColor: 'rgba(0, 0, 0, 0.5)'
                            }
                        },
                        label: {
                            formatter: '{b}: {c} ',  // Display name and value
                            position: 'outside'  // Position labels outside the pie slices
                        }
                    }]
                };

                // Set the options to the chart instance
                myChart.setOption(option);
            },
            error: function (error) {
                console.error("Error fetching chart data: ", error);
            }
        });
    }

    function load_chart1() {
        $.ajax({
            type: "POST",
            async: false,
            url: "index.aspx/GetChartData1",
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                // Log the response for inspection
                var pieData = response.d;  // Extract data from response

                // Initialize ECharts instance
                var myChart = echarts.init(document.getElementById('main1'));

                // Prepare the data in the format expected by ECharts
                // Create a new array to format the labels and values
                var formattedData = pieData.map(item => {
                    return {
                        name: item.name,
                        value: item.value
                    };
                });

                // Define chart options for the pie chart
                var option = {
                    title: {
                        //text: 'DEKI Lot Status Summary',
                        //left: 'center'
                    },
                    tooltip: {
                        trigger: 'item',
                        formatter: '{b}: {c} ({d}%)'  // Format for displaying name, value, and percentage
                    },
                    legend: {
                        orient: 'horizontal',
                        left: 'left'
                    },
                    series: [{
                        name: 'Categories',
                        type: 'pie',
                        radius: '40%',
                        data: formattedData,  // Use the formatted data
                        emphasis: {
                            itemStyle: {
                                shadowBlur: 10,
                                shadowOffsetX: 0,
                                shadowColor: 'rgba(0, 0, 0, 0.5)'
                            }
                        },
                        label: {
                            formatter: '{b}: {c} ',  // Display name and value
                            position: 'outside'  // Position labels outside the pie slices
                        }
                    }]
                };

                // Set the options to the chart instance
                myChart.setOption(option);
            },
            error: function (error) {
                console.error("Error fetching chart data: ", error);
            }
        });
    }

    function adjustModalSize() {
        if ($('input[name="feedback"]:checked').val() == '2') {
            $('#mdl_addlotlbl .modal-dialog').removeClass('modal-lg').addClass('modal-xl');

            $('#with-feedback').removeClass('visually-hidden');
            $('#with-feedback-evidence').removeClass('visually-hidden');

            //$('#txt_deki_pn').val("");

        } else if ($('input[name="feedback"]:checked').val() == '1') {
            $('#mdl_addlotlbl .modal-dialog').removeClass('modal-xl').addClass('modal-lg');

            $('#with-feedback').addClass('visually-hidden');
            $('#with-feedback-evidence').addClass('visually-hidden');
            $('#txt_deki_pn').val("0");
        }
    }

    function checkSelectedValue() {
        if ($('input[name="lotType"]:checked').val() == '1') {

            //$('#required_forms').addClass('visually-hidden');
        } else if ($('input[name="lotType"]:checked').val() == '2') {
            //$('#required_forms').removeClass('visually-hidden');
        }
    }

    function updateHiddenInput(selectId, hiddenInputId) {
        var selectedText = $(selectId).find('option:selected').text();
        $(hiddenInputId).val(selectedText);
    }

    function attachChangeHandler(selectId, hiddenInputId) {
        $(selectId).change(function () {
            updateHiddenInput(this, hiddenInputId);
        });
    }
    var selectHiddenPairs = [

        { select: '#keepsample-select', hidden: '#txt_deki_keepsample' },
        { select: '#defect-select', hidden: '#txt_deki_defect' },
        { select: '#feedback-select', hidden: '#txt_deki_feedback' },
        { select: '#feedbackprocess-select', hidden: '#txt_deki_feedbackprocess' },
        { select: '#rankmode-select', hidden: '#txt_deki_rankmode' },
        { select: '#floor-select', hidden: '#txt_deki_floor' },
        { select: '#issued-select', hidden: '#txt_deki_issued' },
        { select: '#process-select', hidden: '#txt_deki_process' },
        { select: '#location-select', hidden: '#txt_deki_location' },
        { select: '#defecttype-select', hidden: '#txt_deki_defect_type' }
    ];

    function populateselects() {
        selectHiddenPairs.forEach(function (pair) {
            attachChangeHandler(pair.select, pair.hidden);
            $(pair.select).change();

        });
    }

    $(document).ready(function () {
        load_special_devices();
        load_chart();
        load_chart1();
        get_all();

        function updateDefectOptions() {
            var process = $('#process-select option:selected').text();
            var defectType = $('#defecttype-select option:selected').text();



            if (process && defectType) {
                $.ajax({
                    url: 'index.aspx/GetDropdownContentsClass',
                    type: 'POST',
                    contentType: 'application/json; charset=utf-8',
                    dataType: 'json',
                    data: JSON.stringify({ process: process, defectType: defectType }),
                    success: function (response) {
                        var defectSelect = $('#defect-select');
                        defectSelect.empty(); // Clear existing options

                        // Assuming response.d is an array of objects with 'id' and 'defect_description' properties
                        var defects = JSON.parse(response.d);
                        $.each(defects, function (index, defect) {
                            defectSelect.append($('<option>', {
                                value: defect.id,
                                text: defect.defect_description
                            }));
                        });
                    },
                    error: function (xhr, status, error) {
                        console.error('Error fetching defect data:', error);
                    }
                });
            }
        }

        get_all_normal();

        populateselects();


        $('#process-select, #defecttype-select').change(updateDefectOptions);

        $('input[name="feedback"][value="1"]').prop('checked', true);
        $('input[name="lotType"][value="1"]').prop('checked', true);

        adjustModalSize();
        checkSelectedValue();

        $('#with-feedback').addClass('visually-hidden');
        $('#with-feedback-evidence').addClass('visually-hidden');

        $('#txt_lot_type').change(function () {
            checkSelectedValue();
        });

        $('#txt_fb').change(function () {
            adjustModalSize();

        });



        $('#txt_deki_typeoflot').next('.dropdown-menu').find('.dropdown-item').click(function () {
            var selectedText = $(this).text();
            $('#txt_deki_typeoflot').text(selectedText);
        });

        // Handle second dropdown

        $('#txt_deki_keepsample').next('.dropdown-menu').find('.dropdown-item').click(function () {
            var selectedText = $(this).text();
            $('#txt_deki_keepsample').text(selectedText);
        });

        $('#btn_close_edit').click(function () {

            clearValidationClasses();
            $('.form-check-input').prop('checked', false).prop("disabled", false);
            $('#frm_editlot input[type="text"], input[type="number"], textarea').val('');

            get_all();
            get_lot_status();
            get_lot_status_DONE();
            adjustModalSize();
        });

        $('#txt_lotno_edit').on('input', function () {
            this.value = this.value.toUpperCase();
            $('#clear-search1').toggle(this.value.length > 0);
        });

        $('#txt_lotno_edit').on('keypress', function (event) {
            if (event.which === 13) {
                var lotqrdata = $(this).val();
                var lotno;

                if (lotqrdata.length === 252) {
                    lotno = lotqrdata.substring(30, 40);
                } else if (lotqrdata.length === 50) {
                    lotno = lotqrdata.substring(20, 30);
                } else if (lotqrdata.length === 10) {
                    lotno = lotqrdata.substring(0, 10);
                } else {
                    return;
                }

                $("#txt_lotno_edit").val(lotno);
                edit_flow_form($('#txt_lotno_edit').val());
            }
        });

        $('#clear-search1').on('click', function () {
            $('#txt_lotno_edit').val('').trigger('input');
        });


        $('#open_mdleditlot').click(function () {
            $('.form-check-input').prop('checked', false);

            if (!fname && !lname) {
                Swal.fire({
                    icon: "info",
                    title: "Uh-oh..",
                    text: "You need to login first to access this!",

                });
            }
            else {

                $('#mdl_editlotlbl').modal('show');



            }

        });



        $('#btn_edit_lot').click(function () {





            Swal.fire({
                icon: "question",
                title: "Save changes?",
                showCancelButton: true,
                confirmButtonText: "Save",
            }).then((result) => {

                if (result.isConfirmed) {

                    $('.form-check-input').each(function () {
                        var targetid = $(this).data('target');
                        var value = $(this).is(':checked') ? 'true' : 'false';

                        $(targetid).val(value);

                    });



                    edit_lot_flow();
                    $('#mdl_editlotlbl').modal('hide');
                    $('#frm_editlot input[type="text"]').val('');
                }

            });

            get_all();
            get_lot_status();
            get_lot_status_DONE();


        });



        $('#tp_checkbox').change(function () {

            if ($(this).prop('checked') === true) {
                $('#tp_checkbox_t11').prop('checked', false);
            }
        });


        $('#tp_checkbox_t11').change(function () {

            if ($(this).prop('checked') === true) {
                $('#tp_checkbox').prop('checked', false);
            }
        });



        $('#tp_checkbox_edit').change(function () {
            if ($(this).prop('checked') === true) {
                $('#tp_checkbox_t11_edit').prop('checked', false);
            }
        });

        $('#tp_checkbox_t11_edit').change(function () {
            if ($(this).prop('checked') === true) {
                $('#tp_checkbox_edit').prop('checked', false);
            }
        });


        $('#open_mdladdlot1').addClass('active');
        $('#open_mdldone').removeClass('active');
        $('#open_mdlshipping').removeClass('active');
        $('#open_status').removeClass('active');
        $('#open_deki').removeClass('active');

        $('#tab_addlot').removeClass('visually-hidden');
        $('#tab_statuslot').addClass('visually-hidden');
        $('#tab_donelots').addClass('visually-hidden');
        $('#tab_shipping').addClass('visually-hidden');
        $('#tab_shipping').addClass('visually-hidden');
        $('#tab_deki').addClass('visually-hidden');

        $('#open_mdladdlot1').click(function () {
            $('#open_mdladdlot1').addClass('active');
            $('#open_mdldone').removeClass('active');
            $('#open_mdlshipping').removeClass('active');
            $('#open_status').removeClass('active');
            $('#open_deki').removeClass('active');

            $('#tab_addlot').removeClass('visually-hidden');
            $('#tab_statuslot').addClass('visually-hidden');
            $('#tab_donelots').addClass('visually-hidden');
            $('#tab_shipping').addClass('visually-hidden');
            $('#tab_deki').addClass('visually-hidden');
            get_all();
            clear_checkbox();
            load_chart();




        });

        $('#open_mdldone').click(function () {
            $('#open_mdladdlot1').removeClass('active');
            $('#open_mdldone').addClass('active');
            $('#open_mdlshipping').removeClass('active');
            $('#open_status').removeClass('active');
            $('#open_deki').removeClass('active');

            $('#tab_addlot').addClass('visually-hidden');
            $('#tab_statuslot').addClass('visually-hidden');
            $('#tab_donelots').removeClass('visually-hidden');
            $('#tab_shipping').addClass('visually-hidden');
            $('#tab_deki').addClass('visually-hidden');


            get_lot_status_DONE();


        });

        $('#open_mdlshipping').click(function () {
            $('#open_mdladdlot1').removeClass('active');
            $('#open_mdldone').removeClass('active');
            $('#open_mdlshipping').addClass('active');
            $('#open_status').removeClass('active');
            $('#open_deki').removeClass('active');

            $('#tab_addlot').addClass('visually-hidden');
            $('#tab_statuslot').addClass('visually-hidden');
            $('#tab_donelots').addClass('visually-hidden');
            $('#tab_shipping').removeClass('visually-hidden');
            $('#tab_deki').addClass('visually-hidden');
        });

        $('#open_status').click(function () {
            $('#open_mdladdlot1').removeClass('active');
            $('#open_mdldone').removeClass('active');
            $('#open_mdlshipping').removeClass('active');
            $('#open_status').addClass('active');
            $('#open_deki').removeClass('active');

            $('#tab_addlot').addClass('visually-hidden');
            $('#tab_statuslot').removeClass('visually-hidden');
            $('#tab_donelots').addClass('visually-hidden');
            $('#tab_shipping').addClass('visually-hidden');
            $('#tab_deki').addClass('visually-hidden');

            get_lot_status();
        });

        $('#open_deki').click(function () {
            $('#open_mdladdlot1').removeClass('active');
            $('#open_mdldone').removeClass('active');
            $('#open_mdlshipping').removeClass('active');
            $('#open_status').removeClass('active');
            $('#open_deki').addClass('active');

            $('#tab_addlot').addClass('visually-hidden');
            $('#tab_statuslot').addClass('visually-hidden');
            $('#tab_donelots').addClass('visually-hidden');
            $('#tab_shipping').addClass('visually-hidden');
            $('#tab_deki').removeClass('visually-hidden');
            get_all_normal();
            load_chart1();


        });




        load_spinner();
        $.ajax({

            type: "POST",
            url: "index.aspx",
            data: { __EVENTTARGET: "checkSession" },
            success: function (response) {
                unload_spinner();
                if (response.success) {
                    //console.log('Welcome back, ' + response.username + '!');
                    //console.log('Received data:', response.fname);
                    //console.log('Received data:', response.lname);
                    fname = response.fname;
                    lname = response.lname;
                    empno = response.empno;
                    department = response.department;

                    $('#txt_empno').text(empno);
                    $('#txt_name').text(fname + ' ' + lname);
                    $('#txt_dept').text(department);


                    user_permission(response.department);

                    $('#btn_show_loginmodal').text("Logout");
                    $('#staticBackdrop').modal('hide');

                } else {
                    //console.log('Please log in.');
                }
            },
            error: function (xhr, status, error) {
                console.error('Error fetching session:', error);
            }
        });

        var imgno;






        $('#mytbl_wrapper').each(function () {
            $(this).removeClass('visually-hidden');
            //$(this).addClass('visually-hidden');
        });

        $('#mytbl1_wrapper').each(function () {
            //$(this).removeClass('visually-hidden');
            $(this).addClass('visually-hidden');
        });

        //top buttons
        $('#open_mdladdlot').click(function () {
            $('#mytbl_wrapper').each(function () {
                $(this).removeClass('visually-hidden');
                //$(this).addClass('visually-hidden');
            });

            $('#mytbl1_wrapper').each(function () {
                //$(this).removeClass('visually-hidden');
                $(this).addClass('visually-hidden');
            });

            get_all();
        });



        //for pnash images
        $("#png_imgUpload_1").dblclick(function () {

            imgno = "1";
            //console.log("png_imgUpload_1 double clicked");
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_2").dblclick(function () {

            imgno = "2";
            $("#fileInput" + imgno).click();
            //console.log("my img no: " + imgno);
            uploadimg(imgno);
        });

        $("#png_imgUpload_3").dblclick(function () {

            imgno = "3";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_4").dblclick(function () {

            imgno = "4";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        //for os ng images
        $("#png_imgUpload_5").dblclick(function () {

            imgno = "5";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_6").dblclick(function () {

            imgno = "6";
            $("#fileInput" + imgno).click();
            //console.log("my img no: " + imgno);
            uploadimg(imgno);
        });

        $("#png_imgUpload_7").dblclick(function () {

            imgno = "7";
            console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_8").dblclick(function () {

            imgno = "8";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_9").dblclick(function () {

            imgno = "9";
            console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_10").dblclick(function () {

            imgno = "10";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_11").dblclick(function () {

            imgno = "11";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_12").dblclick(function () {

            imgno = "12";
            console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_13").dblclick(function () {

            imgno = "13";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_14").dblclick(function () {

            imgno = "14";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_15").dblclick(function () {

            imgno = "15";
            /*//console.log("my img no: " + imgno);*/
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_16").dblclick(function () {

            imgno = "16";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_17").dblclick(function () {

            imgno = "17";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_18").dblclick(function () {

            imgno = "18";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_19").dblclick(function () {

            imgno = "19";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_20").dblclick(function () {

            imgno = "20";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_21").dblclick(function () {

            imgno = "21";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_22").dblclick(function () {

            imgno = "22";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_23").dblclick(function () {

            imgno = "23";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_24").dblclick(function () {

            imgno = "24";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_25").dblclick(function () {

            imgno = "25";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_26").dblclick(function () {

            imgno = "26";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_27").dblclick(function () {

            imgno = "27";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_28").dblclick(function () {

            imgno = "28";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_29").dblclick(function () {

            imgno = "29";
            //console.log("my img no: " + imgno);
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });


        //uploadimg(imgno);
        $('[id$=png_imgUpload_1]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_2]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_3]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_4]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });
        $('[id$=png_imgUpload_5]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_6]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_7]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });


        $('[id$=png_imgUpload_8]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_9]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_10]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_11]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_12]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_13]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_14]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_15]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_16]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_17]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_18]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_19]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_20]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_21]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_22]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_23]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_24]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_25]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_26]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_27]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_28]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

        $('[id$=png_imgUpload_29]').popover({
            title: 'Uploading Image',
            content: 'Double click the image to upload your image.',
            trigger: 'hover',
            placement: 'bottom'
        });

    });

    var dekikeepsamplingfromresponse;

    function get_deki_data(lot_param, keepsample_param) {
        //console.log("edit clicked: ", lot_param);



        $.ajax({
            url: 'index.aspx/GetDekiData',
            type: 'POST',
            dataType: "JSON",
            data: JSON.stringify({ lotnumber: lot_param, keepsample: keepsample_param }),
            contentType: 'application/json; charset=utf-8',
            success: function (response) {


                console.log("DEKI DATA:", response);

                $('#txt_deki_cavity').val(response.d[0].DekiCavity);
                $('#txt_deki_inspector').val(response.d[0].DekiInspector);
                $('#txt_deki_ks_qty').val(response.d[0].DekiKsQty);
                $('#txt_deki_n').val(response.d[0].DekiN);
                $('#txt_deki_pn').val(response.d[0].DekiPn);
                $('#txt_deki_remarks').val(response.d[0].DekiRemarks);
                $('#txt_deki_tr').val(response.d[0].DekiTrs);
                $('#txt_device').val(response.d[0].device);
                $('#txt_lotno').val(response.d[0].lotnumber);
                $('#txt_lotslipqr').val(response.d[0].qrdata);
                $('#txt_pkg').val(response.d[0].pkg);
                $('#txt_pkg').val(response.d[0].pkg);
                $('#txt_proccesedby').val(empno);
                $('#txt_deki_defect_details').val(response.d[0].DekiDefectDetails);

                dekikeepsamplingfromresponse = response.d[0].DekiKeepSampling;

                $('#txt_deki_keepsample_from_db').val(dekikeepsamplingfromresponse);

                //console.log("HATDOG: ", $('#txt_deki_keepsample_from_db').val());
                var responseValues = {
                    "defect-select": response.d[0].DekiDefect,
                    "feedback-select": response.d[0].DekiFb,
                    "feedbackprocess-select": response.d[0].DekiFbProcess,

                    "process-select": response.d[0].DekiProcess,
                    "location-select": response.d[0].DekiLocation,
                    "defecttype-select": response.d[0].DekiDefectType,


                    "rankmode-select": response.d[0].DekiRankMode,
                    "floor-select": response.d[0].DekiFloor,
                    "issued-select": response.d[0].DekiIssued,
                    "keepsample-select": response.d[0].DekiKeepSampling
                };

                // Function to set the selected option for a given select element
                function setSelectedOption(selectId, value) {
                    var selectElement = document.getElementById(selectId);
                    for (var i = 0; i < selectElement.options.length; i++) {
                        if (selectElement.options[i].text === value) {
                            selectElement.selectedIndex = i;
                            break;
                        }
                    }
                }

                // Loop through each select element and set the selected option
                for (var selectId in responseValues) {
                    if (responseValues.hasOwnProperty(selectId)) {
                        setSelectedOption(selectId, responseValues[selectId]);
                    }
                }

                current_lotno = response.d[0].lotnumber;

                current_modal = "deki";


                checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "28");
                checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "29");

                function setRadioValueById(id, value) {
                    const radio = document.getElementById(id);
                    if (radio && radio.value == value) {
                        radio.checked = true;
                    }
                }

                if (response.d[0].LotType == 'NORMAL') {
                    setRadioValueById('lotType1', '1');
                } else if (response.d[0].LotType == 'MRANK') {
                    setRadioValueById('lotType2', '2');
                }

                if (response.d[0].DekiFeedbackYn == 'NO') {
                    setRadioValueById('fb1', '1'); // NO
                } else if (response.d[0].DekiFeedbackYn == 'YES') {
                    setRadioValueById('fb2', '2'); // YES
                }

                adjustModalSize();
                checkSelectedValue();

                $('#btn_addlot').addClass('visually-hidden');
                $('#btn_addlot_update').removeClass('visually-hidden');

                $('#mdl_addlotlbl').modal('show');
                // Assuming 'response' is an array of objects containing your data



            },
            error: function (error) {
                console.error('Error fetching data:', error);
            }
        });

    }

    function load_lot_status(lot_param, keepsample_param) {
        //console.log("Lot Number:", lot_param);
        //console.log("Keep Sample:", keepsample_param);

        var url = 'index.aspx/get_lotstatus_data';
        var data = JSON.stringify({ lotnumber: lot_param, keepsample: keepsample_param });
        var method = 'POST';

        $.ajax({
            type: method,
            url: url,
            dataType: 'JSON',
            contentType: "application/json; charset=utf-8",
            data: data,
            success: function (response) {
                console.log(response.d);
                //console.log(response.d[0].lotnumber);
                $('#lot_status_lbl').text('Lot Status for ' + response.d[0].lotnumber);

                p_deki = response.d[0].Pnshi_Visual_DEKI;
                p_xray = response.d[0].Pnshi_Xray;
                p_sat = response.d[0].Pnshi_SAT;
                p_decap = response.d[0].Pnshi_DECAP;
                osng_deki = response.d[0].OSNG_Visual_DEKI;
                osng_xray = response.d[0].OSNG_Xray;
                osng_sat = response.d[0].OSNG_Sat;
                osng_decap = response.d[0].OSNG_Decap;
                fta1_deki = response.d[0].FT_A1_Visual_Deki;
                fta1_sat = response.d[0].FT_A1_SAT;
                fta1_decap = response.d[0].FT_A1_DECAP;
                fta2_deki = response.d[0].FT_A2_Visual_Deki;
                fta2_sat = response.d[0].FT_A2_SAT;
                fta2_decap = response.d[0].FT_A2_DECAP;
                fta3_deki = response.d[0].FT_A3_Visual_Deki;
                fta3_sat = response.d[0].FT_A3_SAT;
                fta3_decap = response.d[0].FT_A3_DECAP;
                fta4_deki = response.d[0].FT_A4_Visual_Deki;
                fta4_sat = response.d[0].FT_A4_SAT;
                fta4_decap = response.d[0].FT_A4_DECAP;
                fta5_deki = response.d[0].FT_A5_Visual_Deki;
                fta5_sat = response.d[0].FT_A5_SAT;
                fta5_decap = response.d[0].FT_A5_DECAP;
                tp_deki = response.d[0].TP_Visual_Deki;
                tp_sat = response.d[0].TP_SAT;
                tp_deki1 = response.d[0].TP_Visual_Deki1;
                tp_m_sat = response.d[0].TP_M_Visual_Deki;
                load_button_vis(lot_param);
                console.log(response.d);
                console.log(p_deki);
                console.log(response.d[0].Pnshi_Visual_DEKI);
            }
        });
     

        var c_p_deki = '';
        var c_p_xray = '';
        var c_p_sat = '';
        var c_p_decap = '';

        var c_os_deki = '';
        var c_os_xray = '';
        var c_os_sat = '';
        var c_os_decap = '';

        var c_fta1_deki = '';
        var c_fta1_sat = '';
        var c_fta1_decap = '';

        var c_fta2_deki = '';
        var c_fta2_sat = '';
        var c_fta2_decap = '';

        var c_fta3_deki = '';
        var c_fta3_sat = '';
        var c_fta3_decap = '';

        var c_fta4_deki = '';
        var c_fta4_sat = '';
        var c_fta4_decap = '';

        var c_fta5_deki = '';
        var c_fta5_sat = '';
        var c_fta5_decap = '';

        var c_tp_deki = '';
        var c_tp_sat = '';

        var c_tp_deki1 = '';

        var c_tp_m_sat = '';



        var contents = '';
        var title = '';

        $('.dropdown-menu').on('mouseenter', '.dropdown-item', function () {
            // Get the text or a data attribute of the hovered item
            var itemName = $(this).text(); // using data-item-name
            // Alternatively, you could use $(this).text();
            //console.log(itemName);
            // Change the contents of another element based on the hovered item
            switch (itemName) {
                case 'Edit Pnashi NG':
                    console.log("The Data is " + p_deki);
                    console.log("The Data is " + p_xray);
                    console.log("The Data is " + p_sat);
                    console.log("The Data is " + p_decap);
                    //console.log('entered case 1');
                    if (p_deki === 'DONE') {
                        c_p_deki = '<i class="fa fa-check"></i>';
                    } else {
                        c_p_deki = '<i class="fa fa-xmark"></i>';
                    }

                    if (p_xray === 'DONE') {
                        c_p_xray = '<i class="fa fa-check"></i>';
                    } else {
                        c_p_xray = '<i class="fa fa-xmark"></i>';
                    }

                    if (p_sat === 'DONE') {
                        c_p_sat = '<i class="fa fa-check"></i>';
                    } else {
                        c_p_sat = '<i class="fa fa-xmark"></i>';
                    }

                    if (p_decap === 'DONE') {
                        c_p_decap = '<i class="fa fa-check"></i>';
                    } else {
                        c_p_decap = '<i class="fa fa-xmark"></i>';
                    }

                    title = 'PNASHI NG STATUS'
                    contents = '<div class="row"><div class="col-7">DEKI: </div> <div class="col">' + c_p_deki + '</div></div>' +
                        '<div class="row"><div class="col-7">XRAY: </div> <div class="col">' + c_p_xray + '</div></div>' +
                        '<div class="row"><div class="col-7">SAT:  </div> <div class="col">' + c_p_sat + '</div></div>' +
                        '<div class="row"><div class="col-7">DECAP:</div> <div class="col">' + c_p_decap + '</div></div>';



                    $(this).popover('dispose');

                    $(this).popover({
                        title: title,
                        content: contents,
                        trigger: 'hover',
                        placement: 'left',
                        html: true
                    });

                    $(this).popover('show');


                    break;


                case 'Edit OS NG':

                    //console.log('entered case 2');
                    if (osng_deki === 'DONE') {
                        c_os_deki = '<i class="fa fa-check"></i>';
                    } else {
                        c_os_deki = '<i class="fa fa-xmark"></i>';
                    }

                    if (osng_xray === 'DONE') {
                        c_os_xray = '<i class="fa fa-check"></i>';
                    } else {
                        c_os_xray = '<i class="fa fa-xmark"></i>';
                    }

                    if (osng_sat === 'DONE') {
                        c_os_sat = '<i class="fa fa-check"></i>';
                    } else {
                        c_os_sat = '<i class="fa fa-xmark"></i>';
                    }

                    if (osng_decap === 'DONE') {
                        c_os_decap = '<i class="fa fa-check"></i>';
                    } else {
                        c_os_decap = '<i class="fa fa-xmark"></i>';
                    }

                    title = 'OS NG STATUS'
                    contents = '<div class="row"><div class="col-7">DEKI: </div> <div class="col" style="color: crimson">' + c_os_deki + '</div></div>' +
                        '<div class="row"><div class="col-7">XRAY: </div> <div class="col" style="color: crimson">' + c_os_xray + '</div></div>' +
                        '<div class="row"><div class="col-7">SAT:  </div> <div class="col" style="color: crimson">' + c_os_sat + '</div></div>' +
                        '<div class="row"><div class="col-7">DECAP:</div> <div class="col" style="color: crimson">' + c_os_decap + '</div></div>';

                    $(this).popover('dispose');

                    $(this).popover({
                        title: title,
                        content: contents,
                        trigger: 'hover',
                        placement: 'left',
                        html: true
                    });

                    $(this).popover('show');


                    break;

                case 'Edit FT A1 NG':


                    //console.log('entered case 3');
                    if (fta1_deki === 'DONE') {
                        c_fta1_deki = '<i class="fa fa-check"></i>';
                    } else {
                        c_fta1_deki = '<i class="fa fa-xmark"></i>';
                    }

                    if (fta1_sat === 'DONE') {
                        c_fta1_sat = '<i class="fa fa-check"></i>';
                    } else {
                        c_fta1_sat = '<i class="fa fa-xmark"></i>';
                    }

                    if (fta1_decap === 'DONE') {
                        c_fta1_decap = '<i class="fa fa-check"></i>';
                    } else {
                        c_fta1_decap = '<i class="fa fa-xmark"></i>';
                    }

                    title = 'FT A1 NG STATUS'   
                    contents = '<div class="row"><div class="col-7">DEKI: </div> <div class="col">' + c_fta1_deki + '</div></div>' +
                        '<div class="row"><div class="col-7">SAT:  </div> <div class="col">' + c_fta1_sat + '</div></div>' +
                        '<div class="row"><div class="col-7">DECAP:</div> <div class="col">' + c_fta1_decap + '</div></div>';





                    $(this).popover('dispose');

                    $(this).popover({
                        title: title,
                        content: contents,
                        trigger: 'hover',
                        placement: 'left',
                        html: true
                    });

                    $(this).popover('show');

                    break;

                case 'Edit FT A2 NG':


                    //console.log('entered case 3');
                    if (fta2_deki === 'DONE') {
                        c_fta2_deki = '<i class="fa fa-check"></i>';
                    } else {
                        c_fta2_deki = '<i class="fa fa-xmark"></i>';
                    }

                    if (fta2_sat === 'DONE') {
                        c_fta2_sat = '<i class="fa fa-check"></i>';
                    } else {
                        c_fta2_sat = '<i class="fa fa-xmark"></i>';
                    }

                    if (fta2_decap === 'DONE') {
                        c_fta2_decap = '<i class="fa fa-check"></i>';
                    } else {
                        c_fta2_decap = '<i class="fa fa-xmark"></i>';
                    }

                    title = 'FT A2 NG STATUS'
                    contents = '<div class="row"><div class="col-7">DEKI: </div> <div class="col">' + c_fta2_deki + '</div></div>' +
                        '<div class="row"><div class="col-7">SAT:  </div> <div class="col">' + c_fta2_sat + '</div></div>' +
                        '<div class="row"><div class="col-7">DECAP:</div> <div class="col">' + c_fta2_decap + '</div></div>';





                    $(this).popover('dispose');

                    $(this).popover({
                        title: title,
                        content: contents,
                        trigger: 'hover',
                        placement: 'left',
                        html: true
                    });

                    $(this).popover('show');

                    break;


                case 'Edit FT A3 NG':


                    //console.log('entered case 3');
                    if (fta3_deki === 'DONE') {
                        c_fta3_deki = '<i class="fa fa-check"></i>';
                    } else {
                        c_fta3_deki = '<i class="fa fa-xmark"></i>';
                    }

                    if (fta3_sat === 'DONE') {
                        c_fta3_sat = '<i class="fa fa-check"></i>';
                    } else {
                        c_fta3_sat = '<i class="fa fa-xmark"></i>';
                    }

                    if (fta3_decap === 'DONE') {
                        c_fta3_decap = '<i class="fa fa-check"></i>';
                    } else {
                        c_fta3_decap = '<i class="fa fa-xmark"></i>';
                    }

                    title = 'FT A3 NG STATUS'
                    contents = '<div class="row"><div class="col-7">DEKI: </div> <div class="col">' + c_fta3_deki + '</div></div>' +
                        '<div class="row"><div class="col-7">SAT:  </div> <div class="col">' + c_fta3_sat + '</div></div>' +
                        '<div class="row"><div class="col-7">DECAP:</div> <div class="col">' + c_fta3_decap + '</div></div>';





                    $(this).popover('dispose');

                    $(this).popover({
                        title: title,
                        content: contents,
                        trigger: 'hover',
                        placement: 'left',
                        html: true
                    });

                    $(this).popover('show');

                    break;


                case 'Edit FT A4 NG':


                    //console.log('entered case 3');
                    if (fta4_deki === 'DONE') {
                        c_fta4_deki = '<i class="fa fa-check"></i>';
                    } else {
                        c_fta4_deki = '<i class="fa fa-xmark"></i>';
                    }

                    if (fta4_sat === 'DONE') {
                        c_fta4_sat = '<i class="fa fa-check"></i>';
                    } else {
                        c_fta4_sat = '<i class="fa fa-xmark"></i>';
                    }

                    if (fta4_decap === 'DONE') {
                        c_fta4_decap = '<i class="fa fa-check"></i>';
                    } else {
                        c_fta4_decap = '<i class="fa fa-xmark"></i>';
                    }

                    title = 'FT A4 NG STATUS'
                    contents = '<div class="row"><div class="col-7">DEKI: </div> <div class="col">' + c_fta4_deki + '</div></div>' +
                        '<div class="row"><div class="col-7">SAT:  </div> <div class="col">' + c_fta4_sat + '</div></div>' +
                        '<div class="row"><div class="col-7">DECAP:</div> <div class="col">' + c_fta4_decap + '</div></div>';





                    $(this).popover('dispose');

                    $(this).popover({
                        title: title,
                        content: contents,
                        trigger: 'hover',
                        placement: 'left',
                        html: true
                    });

                    $(this).popover('show');

                    break;

                case 'Edit FT A5 NG':


                    //console.log('entered case 3');
                    if (fta5_deki === 'DONE') {
                        c_fta5_deki = '<i class="fa fa-check"></i>';
                    } else {
                        c_fta5_deki = '<i class="fa fa-xmark"></i>';
                    }

                    if (fta5_sat === 'DONE') {
                        c_fta5_sat = '<i class="fa fa-check"></i>';
                    } else {
                        c_fta5_sat = '<i class="fa fa-xmark"></i>';
                    }

                    if (fta5_decap === 'DONE') {
                        c_fta5_decap = '<i class="fa fa-check"></i>';
                    } else {
                        c_fta5_decap = '<i class="fa fa-xmark"></i>';
                    }

                    title = 'FT A5 NG STATUS'
                    contents = '<div class="row"><div class="col-7">DEKI: </div> <div class="col">' + c_fta5_deki + '</div></div>' +
                        '<div class="row"><div class="col-7">SAT:  </div> <div class="col">' + c_fta5_sat + '</div></div>' +
                        '<div class="row"><div class="col-7">DECAP:</div> <div class="col">' + c_fta5_decap + '</div></div>';





                    $(this).popover('dispose');

                    $(this).popover({
                        title: title,
                        content: contents,
                        trigger: 'hover',
                        placement: 'left',
                        html: true
                    });

                    $(this).popover('show');

                    break;


                case 'Edit TP NG DEKI':


                    //console.log('entered case 3');
                    if (tp_deki1 === 'DONE') {
                        c_tp_deki1 = '<i class="fa fa-check"></i>';
                    } else {
                        c_tp_deki1 = '<i class="fa fa-xmark"></i>';
                    }

                    title = 'TP NG DEKI STATUS'
                    contents = '<div class="row"><div class="col-7">DEKI: </div> <div class="col">' + c_tp_deki1 + '</div></div>';





                    $(this).popover('dispose');

                    $(this).popover({
                        title: title,
                        content: contents,
                        trigger: 'hover',
                        placement: 'left',
                        html: true
                    });

                    $(this).popover('show');

                    break;

                case 'Edit TP NG with QAT':


                    //console.log('entered case 3');
                    if (tp_deki === 'DONE') {
                        c_tp_deki = '<i class="fa fa-check"></i>';
                    } else {
                        c_tp_deki = '<i class="fa fa-xmark"></i>';
                    }

                    if (tp_sat === 'DONE') {
                        c_tp_sat = '<i class="fa fa-check"></i>';
                    } else {
                        c_tp_sat = '<i class="fa fa-xmark"></i>';
                    }


                    title = 'TP NG with QAT STATUS'
                    contents = '<div class="row"><div class="col-7">DEKI: </div> <div class="col">' + c_tp_deki + '</div></div>' +
                        '<div class="row"><div class="col-7">SAT:  </div> <div class="col">' + c_tp_sat + '</div></div>';





                    $(this).popover('dispose');

                    $(this).popover({
                        title: title,
                        content: contents,
                        trigger: 'hover',
                        placement: 'left',
                        html: true
                    });

                    $(this).popover('show');

                    break;

                case 'Edit TP MECHA':


                    //console.log('entered case 3');
                    if (tp_m_sat === 'DONE') {
                        c_tp_m_sat = '<i class="fa fa-check"></i>';
                    } else {
                        c_tp_m_sat = '<i class="fa fa-xmark"></i>';
                    }




                    title = 'TP Mecha NG STATUS'
                    contents = '<div class="row"><div class="col-7">DEKI:  </div> <div class="col">' + c_tp_m_sat + '</div></div>';





                    $(this).popover('dispose');

                    $(this).popover({
                        title: title,
                        content: contents,
                        trigger: 'hover',
                        placement: 'left',
                        html: true
                    });

                    $(this).popover('show');

                    break;



                default:


                    title = 'ERROR'
                    contents = '<p>CANT LOAD POPPER REFRESH WEBSITE</p>';

                    break;
            }

            //console.log(title, contents);
            //$('.dropdown-item').popover({
            //    title: title,
            //    content: contents,
            //    trigger: 'hover',
            //    placement: 'left',
            //    html: true
            //});


        });


    }

    function load_button_vis(lot_param) {

        var url;
        var data;
        var method;

        url = 'index.aspx/get_buttons_vis';
        data = JSON.stringify({ lotnumber: lot_param });
        method = 'POST';

        $.ajax({
            type: method,
            url: url,
            dataType: 'JSON',
            contentType: "application/json; charset=utf-8",
            data: data,
            success: function (response) {

                const buttonMapping = [
                    { btnId: '.my-btn-1', responseKey: 'pnashing' },
                    { btnId: '.my-btn-2', responseKey: 'osng' },
                    { btnId: '.my-btn-3', responseKey: 'fta1ng' },
                    { btnId: '.my-btn-4', responseKey: 'fta2ng' },
                    { btnId: '.my-btn-5', responseKey: 'fta3ng' },
                    { btnId: '.my-btn-6', responseKey: 'fta4ng' },
                    { btnId: '.my-btn-7', responseKey: 'fta5ng' },
                    { btnId: '.my-btn-8', responseKey: 'tpng' },
                    { btnId: '.my-btn-9', responseKey: 'tpng1' },
                    { btnId: '.my-btn-10', responseKey: 'tpmng' }
                ];


                buttonMapping.forEach(function (mapping) {
                    if (response.d[0][mapping.responseKey] === 'false') { // change true by - 13486 recent value false
                        //console.log(mapping.responseKey + ": " + response.d[0][mapping.responseKey]);
                        $(mapping.btnId).addClass('visually-hidden');
                    } else {
                        //console.log(mapping.responseKey + ": " + response.d[0][mapping.responseKey]);
                        $(mapping.btnId).removeClass('visually-hidden');
                    }
                });


            }
        });

    }

    function uploadimg(imgnoparam) {
        load_spinner();
        $("#fileInput" + imgnoparam).change(function () {
            var formData = new FormData();
            var file = $("#fileInput" + imgnoparam)[0].files[0];
            var file2 = $("#fileInput" + imgnoparam).get(0).files[0];
            var desiredFileName = current_modal + "_" + current_lotno + "_" + imgnoparam;
            if (file2) {
                var reader = new FileReader();
            }

            reader.onload = function () {
                $("#png_imgUpload_" + imgnoparam).attr("src", reader.result);
            }
            reader.readAsDataURL(file2);

            formData.append("file", file);
            formData.append("desiredFileName", desiredFileName);
            formData.append("current_modal", current_modal);
            //formData.append("current_lotno", current_lotno);

            $.ajax({
                url: 'UploadHandler.ashx',
                type: 'POST',
                async: false,
                contentType: false,
                processData: false,
                data: formData,
                success: function (response) {

                    //console.log(response);

                    //console.log("found img");

                    //console.log(current_modal + ", " + current_lotno + "_" + imgnoparam);

                    //var newImagePath = "http://172.26.220.59/mracs/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_" + imgnoparam + ".png" + "?t=" + new Date().getTime();

                    var newImagePath = baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_" + imgnoparam + ".png" + "?t=" + new Date().getTime();

                    $("#png_imgUpload_" + imgnoparam).attr("src", newImagePath);

                },
                error: function () {
                    Swal.fire({
                        icon: "error",
                        title: "Oops..",
                        text: error
                    });
                }
            });
        });
        unload_spinner();
    }
    //setfocus
    $('#txt_lotslipqr').on('input', function () {
        this.value = this.value.toUpperCase();
    });


    $('#keepsample-select').on('keypress', function (event) {
        if (event.which === 13) {
            $('#txt_deki_ks_qty').focus();
        }
    });

    $('#txt_deki_ks_qty').on('keypress', function (event) {
        if (event.which === 13) {
            $('#txt_deki_pn').focus();
        }
    });

    $('#txt_deki_pn').on('keypress', function (event) {
        if (event.which === 13) {
            $('#txt_deki_n').focus();
        }
    });

    $('#txt_deki_n').on('keypress', function (event) {
        if (event.which === 13) {
            $('#txt_deki_remarks').focus();
        }
    });

    $('#txt_deki_remarks').on('keypress', function (event) {
        if (event.which === 13) {
            $('#btn_addlot').focus();
        }
    });

    $('#location-select').on('keypress', function (event) {
        if (event.which === 13) {
            $('#btn_addlot').focus();
        }
    });

    $('#txt_lotslipqr').on('keypress', function (event) {
        if (event.which === 13) {
            var lotqrdata = $(this).val();


            if (lotqrdata.length === 252) {





                lotdata(lotqrdata);
                $('#keepsample-select').focus();
                //Swal.fire({
                //    icon: "success",
                //    title: "Yeeeyyy!",
                //    text: "You entered a valid Lot QR!",
                //    timer: 1500
                //});


            } else if (lotqrdata.length === 50) {

                chigiridata(lotqrdata);
                $('#keepsample-select').focus();

            } else {
                $('#txt_lotslipqr').val('');

                Swal.fire({
                    icon: "error",
                    title: "Oops..",
                    text: "It looks like you entered an invalid Lot or Chigiri QR!",

                });

            }

        }
    });

    function chigiridata(lotqrdata) {



        $('#txt_pkg').val(lotqrdata.substring(40, 50));
        $('#txt_device').val(lotqrdata.substring(0, 20));
        $('#txt_lotno').val(lotqrdata.substring(20, 30));
        $('#txt_proccesedby').val(empno);
    }

    function lotdata(lotqrdata) {
        //display lot qr data

        //status, /
        //qrdata, /
        //pkg, /
        //device, /
        //lotnumber, /
        //proceedby, /
        //qty /

        $('#txt_pkg').val(lotqrdata.substring(0, 10));
        $('#txt_device').val(lotqrdata.substring(10, 30));
        $('#txt_lotno').val(lotqrdata.substring(30, 40));
        $('#txt_proccesedby').val(empno);
        $('#txt_status').val("PNASH NG");


        lotqr = lotqrdata;
        pkg = lotqrdata.substring(0, 10);
        device = lotqrdata.substring(10, 30);
        lotno = lotqrdata.substring(30, 40);





        //console.log(lotqr);
        //console.log(pkg);
        //console.log(device);
        //console.log(lotno);
    }

    $('#open_mdladdlot').click(function () {

        $('#frm_addlot select').prop('selectedIndex', -1);

        if (!fname && !lname) {
            Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!",

            });
        } else {
            $('#btn_addlot').removeClass('visually-hidden');
            $('#btn_addlot_update').addClass('visually-hidden');
            $('#mdl_addlotlbl').modal('show');

            if ($('#txt_lotno').val() === '') {
                //console.log("empty");

                $('#txt_deki_inspector').val(empno);
                $('#png_imgUpload_28').attr('src', 'default.png');
                $('#png_imgUpload_29').attr('src', 'default.png');

            }



        }
    });

    function checkValidity($input) {
        if ($.trim($input.val()) === '') {
            $input.removeClass('is-valid').addClass('is-invalid');
        } else {
            $input.removeClass('is-invalid').addClass('is-valid');
        }
    }

    $('#btn_close_addlot').click(function () {
        clearValidationClasses();
        //$('#frm_addlot input[type="text"], input[type="number"], textarea').val('');
        $('#frm_addlot input[type="text"], input[type="number"], textarea').not('#txt_deki_inspector').val('');
        $('#txt_deki_inspector').val(empno);
        $('#frm_addlot select').prop('selectedIndex', -1);
        //$('#frm_addlot input[type="radio"]').prop('checked', false);
        clear_checkbox();
        get_all();
        //get_lot_status();
        //get_lot_status_DONE();
    });

    $('#btn_addlot').click(function () {
        populateselects();

        clearValidationClasses();

        $('.form-check-input').each(function () {
            setHiddenInput($(this));
        });

        var option1 = $('#fb1').is(':checked');
        var option2 = $('#fb2').is(':checked');

        var isValid = true;

        if (option1) {

            var elementIds = [
                '#txt_lotslipqr',
                '#txt_pkg',
                '#txt_device',
                '#txt_deki_inspector',
                '#txt_lotno',
                '#keepsample-select',
                '#txt_deki_ks_qty',
                '#txt_deki_pn',
                '#txt_deki_n',
                //'#txt_deki_remarks',
                //'#process-select',
                '#location-select'
                //'#defect-select',
                //'#txt_deki_defect_details',
                //'#feedback-select',
                //'#rankmode-select',
                //'#feedbackprocess-select',
                //'#floor-select',
                //'#txt_deki_cavity',
                //'#issued-select',
                //'#txt_deki_tr'
            ];

            elementIds.forEach(function (id) {
                var element = $(id);
                if (element.length && !validateElement(element)) {
                    isValid = false;
                }
            });

        } else if (option2) {
            // Validate all visible elements in the form
            var elementIds = [
                '#txt_lotslipqr',
                '#txt_pkg',
                '#txt_device',
                '#txt_deki_inspector',
                '#txt_lotno',
                '#keepsample-select',
                '#txt_deki_ks_qty',
                '#txt_deki_pn',
                '#txt_deki_n',
                //'#txt_deki_remarks',
                '#defect-select',
                '#txt_deki_defect_details',
                '#feedback-select',
                '#rankmode-select',
                '#feedbackprocess-select',
                '#floor-select',
                '#txt_deki_cavity',
                '#issued-select',
                //'#txt_deki_tr',
                '#process-select',
                '#location-select',
                '#defecttype-select'
            ];

            elementIds.forEach(function (id) {
                var element = $(id);
                if (element.length && !validateElement(element)) {
                    isValid = false;
                }
            });
        }
        //console.log("isvalid: ", isValid, ", option: 1:", option1, " 2:", option2);
        if (isValid) {
            //console.log("ok na po ");
            save_data();
            addlot();
            //get_all();
            //get_lot_status();
            //get_lot_status_DONE();
            clear_checkbox();
            get_all_normal();
            load_chart1();
            load_chart();

            //$('#frm_addlot input[type="text"], input[type="number"], textarea').val('');


            //$('#frm_addlot input[type="text"], input[type="number"], textarea').not('#txt_deki_inspector').val('');


            /* $('#frm_addlot select').prop('selectedIndex', -1);*/


            var option1 = $('#fb1').is(':checked');
            var option2 = $('#fb2').is(':checked');

            console.log(option1);
            console.log(option2);


            if (option2) {//NO
                $('#frm_addlot input[type="text"], #frm_addlot input[type="number"], #frm_addlot textarea').each(function () {
                    if (this.id !== 'txt_deki_inspector' && this.id !== 'txt_deki_pn') {
                        $(this).val('');
                    }
                });
                //$('#frm_addlot input[type="text"], input[type="number"], textarea').not('#txt_deki_inspector, #txt_deki_pn').val('');
                $('#frm_addlot select').not('#location-select').val('');


            }
            else if (option1) {//YES

                $('#frm_addlot input[type="text"], input[type="number"], textarea').not('#txt_deki_inspector').val('');
                $('#frm_addlot select').not('#location-select').val('');

            }

            adjustModalSize();
            //$('#frm_addlot input[type="radio"]').prop('checked', false);
            $('#txt_deki_inspector, #txt_deki_pn').val(empno);



        }





    });

    $('#btn_show_loginmodal').click(function () {


        if ($(this).text() === "Login") {
            if (!fname && !lname) {
                /* console.log('bobo mag code');*/
                $('#staticBackdrop').modal('show');

            } else {
                //donothing
            }
        } else if ($(this).text() === "Logout") {
            fname = "";
            lname = "";

            $('#txt_empno').text("Empno");
            $('#txt_name').text("Name");
            $('#txt_dept').text("Department");

            $(this).text("Login");



            const Toast = Swal.mixin({
                toast: true,
                position: "top-start",
                showConfirmButton: false,
                timer: 3000,
                timerProgressBar: true,
                didOpen: (toast) => {
                    //toast.onmouseenter = Swal.stopTimer;
                    //toast.onmouseleave = Swal.resumeTimer;
                }
            });

            Toast.fire({
                icon: "info",
                title: "Logged out successfully"
            });


        }


    });

    $(document).on("keypress", "#password", function (e) {
        if (e.which == 13) {
            login($('#username').val(), $('#password').val());
        }
    })

    $("#btn_login").click(function () {
        login($('#username').val(), $('#password').val());

        $('#username').val('');
        $('#password').val('');

        /*            $('.form input[type="text"]').val('');*/



    });

    var isdisabled;

    function user_permission(param_department) {
        //RESTRICTION WIP
        if (param_department === 'DEKI') {
            isdisabled = "no";
            $('#open_mdladdlot').removeClass('disabled').prop('disabled', false);
            $('#open_deki').removeClass('visually-hidden');
            $('#open_mdladdlot1').addClass('visually-hidden');
            $('#open_status').addClass('visually-hidden');
            $('#open_mdldone').addClass('visually-hidden');
            $('#open_mdlshipping').addClass('visually-hidden');

            $('#tab_deki').removeClass('visually-hidden');
            $('#tab_addlot').addClass('visually-hidden');
            //@@@@@@@@@@@@@@@@@@@@@-------------PNASHI visual insp
            var elements1 = $('#pnash_deki_user').find('input');
            var elements2 = $('#pnash_xray_user').find('input');
            var elements3 = $('#pnash_sat_user').find('input');
            var elements4 = $('#pnash_decap_user').find('input');

            elements1.prop('readonly', false);
            elements2.prop('readonly', true);
            elements3.prop('readonly', true);
            elements4.prop('readonly', true);

            document.getElementById('png_imgUpload_1').style.pointerEvents = 'auto';
            document.getElementById('png_imgUpload_2').style.pointerEvents = 'none';
            document.getElementById('png_imgUpload_3').style.pointerEvents = 'none';
            document.getElementById('png_imgUpload_4').style.pointerEvents = 'none';
            document.getElementById('png_imgUpload_5').style.pointerEvents = 'none';
            document.getElementById('png_imgUpload_6').style.pointerEvents = 'none';

            document.getElementById('png_imgUpload_28').style.pointerEvents = 'auto';
            document.getElementById('png_imgUpload_29').style.pointerEvents = 'auto';
        }
        //added by -134886
        else if (param_department === 'SHIPPING') {
            isdisabled = "no";
            $('#open_mdladdlot').removeClass('disabled').prop('disabled', false);

            // Hide all other modals and show only shipping
            $('#open_deki').addClass('visually-hidden');
            $('#open_mdladdlot1').addClass('visually-hidden');
            $('#open_status').addClass('visually-hidden');
            $('#open_mdldone').addClass('visually-hidden');
            $('#open_mdlshipping').removeClass('visually-hidden'); // Show only shipping modal

            // Hide all other tabs and show only shipping tab
            $('#tab_deki').addClass('visually-hidden');
            $('#tab_addlot').addClass('visually-hidden');
            $('#tab_shipping').removeClass('visually-hidden'); // Make sure this tab exists

            // Set readonly permissions
            var elements1 = $('#pnash_deki_user').find('input');
            var elements2 = $('#pnash_xray_user').find('input');
            var elements3 = $('#pnash_sat_user').find('input');
            var elements4 = $('#pnash_decap_user').find('input');

            elements1.prop('readonly', true);
            elements2.prop('readonly', true);
            elements3.prop('readonly', true);
            elements4.prop('readonly', false);

            // Enable only relevant image uploads
            document.getElementById('png_imgUpload_1').style.pointerEvents = 'auto';
            document.getElementById('png_imgUpload_2').style.pointerEvents = 'none';
            document.getElementById('png_imgUpload_3').style.pointerEvents = 'none';
            document.getElementById('png_imgUpload_4').style.pointerEvents = 'none';
            document.getElementById('png_imgUpload_5').style.pointerEvents = 'none';
            document.getElementById('png_imgUpload_6').style.pointerEvents = 'none';

            document.getElementById('png_imgUpload_28').style.pointerEvents = 'auto';
            document.getElementById('png_imgUpload_29').style.pointerEvents = 'auto';
        }


        else if (param_department === 'XSD') {
            isdisabled = "yes";
            $('#open_mdladdlot').addClass('disabled').prop('disabled', true);
            $('#open_deki').addClass('visually-hidden');
            $('#open_mdladdlot1').removeClass('visually-hidden');
            $('#open_status').removeClass('visually-hidden');
            $('#open_mdldone').removeClass('visually-hidden');
            $('#open_mdlshipping').removeClass('visually-hidden');

            $('#tab_deki').addClass('visually-hidden');
            $('#tab_addlot').removeClass('visually-hidden');

            //@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@-----------PNASHI NG
            var elements1 = $('#pnash_deki_user').find('input');
            var elements2 = $('#pnash_xray_user').find('input');
            var elements3 = $('#pnash_sat_user').find('input');
            var elements4 = $('#pnash_decap_user').find('input');

            elements1.prop('readonly', true);
            elements2.prop('readonly', false);
            elements3.prop('readonly', false);
            elements4.prop('readonly', false);

            document.getElementById('png_imgUpload_1').style.pointerEvents = 'none';
            document.getElementById('png_imgUpload_2').style.pointerEvents = 'auto';
            document.getElementById('png_imgUpload_3').style.pointerEvents = 'auto';
            document.getElementById('png_imgUpload_4').style.pointerEvents = 'auto';
            document.getElementById('png_imgUpload_5').style.pointerEvents = 'auto';
            document.getElementById('png_imgUpload_6').style.pointerEvents = 'auto';

            document.getElementById('png_imgUpload_28').style.pointerEvents = 'auto';
            document.getElementById('png_imgUpload_29').style.pointerEvents = 'auto';

        } else if (param_department === 'ALL') {
            isdisabled = "no";
            $('#open_mdladdlot').removeClass('disabled').prop('disabled', false);
            //@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@-----------PNASHI NG
            $('#open_deki').removeClass('visually-hidden');
            $('#open_mdladdlot1').removeClass('visually-hidden');
            $('#open_status').removeClass('visually-hidden');
            $('#open_mdldone').removeClass('visually-hidden');
            $('#open_mdlshipping').removeClass('visually-hidden');

            var elements1 = $('#pnash_deki_user').find('input');
            var elements2 = $('#pnash_xray_user').find('input');
            var elements3 = $('#pnash_sat_user').find('input'); 
            var elements4 = $('#pnash_decap_user').find('input');

            elements1.prop('readonly', false);
            elements2.prop('readonly', false);
            elements3.prop('readonly', false);
            elements4.prop('readonly', false);

            document.getElementById('png_imgUpload_1').style.pointerEvents = 'auto';
            document.getElementById('png_imgUpload_2').style.pointerEvents = 'auto';
            document.getElementById('png_imgUpload_3').style.pointerEvents = 'auto';
            document.getElementById('png_imgUpload_4').style.pointerEvents = 'auto';
            document.getElementById('png_imgUpload_5').style.pointerEvents = 'auto';
            document.getElementById('png_imgUpload_6').style.pointerEvents = 'auto';

            document.getElementById('png_imgUpload_28').style.pointerEvents = 'auto';
            document.getElementById('png_imgUpload_29').style.pointerEvents = 'auto';
            //@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@


        }
    }

    function login() {
        var username = $('#username').val();
        var password = $('#password').val();
        load_spinner();
        $.ajax({
            type: "POST",
            url: "index.aspx",
            data: {
                __EVENTTARGET: "login",
                username: username,
                password: password
            },
            success: function (response) {
                //console.log(response.success, response.username);

                if (response.success) {
                    location.reload();
                    //console.log('Received data:', response.fname);
                    //console.log('Received data:', response.lname);
                    fname = response.fname;
                    lname = response.lname;
                    empno = response.empno;
                    department = response.process;
                    //console.log(fname, lname, department);
                    $('#txt_empno').text(empno);
                    $('#txt_name').text(fname + ' ' + lname);
                    $('#txt_dept').text(department);


                    user_permission(response.process);

                    $('#btn_show_loginmodal').text("Logout");
                    $('#staticBackdrop').modal('hide');

                    const Toast = Swal.mixin({
                        toast: true,
                        position: "top-start",
                        showConfirmButton: false,
                        timer: 3000,
                        timerProgressBar: true,
                        didOpen: (toast) => {
                            //toast.onmouseenter = Swal.stopTimer;
                            //toast.onmouseleave = Swal.resumeTimer;
                        }
                    });
                    Toast.fire({
                        icon: "success",
                        title: "Hello  " + fname + " welcome back! :>"
                    });



                }


                else {
                    Swal.fire({
                        icon: "error",
                        title: "Ooops!",
                        text: "You entered an Invalid Username or Password!",

                    });
                }
            },
            error: function (xhr, status, error) {
                console.error('Error during login:', error);
            }
        });
        unload_spinner();
    }

    function addlot() {
        load_spinner();
        var url;
        var data;
        var method;

        url = 'index.aspx/addlot';
        data = JSON.stringify($("#frm_addlot").serializeJSON());
        method = 'POST';

        $.ajax({
            type: method,
            url: url,
            dataType: 'JSON',
            contentType: "application/json; charset=utf-8",
            data: data,
            success: function (response) {


                console.log("Eto Add Lot"+ response.d);

                if (response.d == 'Exists') {
                    Swal.fire({
                        icon: "error",
                        title: "Oops..",
                        text: "Lot already existing!",

                    });


                    $('#txt_deki_inspector').val(empno);
                    console.log($('#txt_empno').val());
                }

                else if (response.d == 'NoExists') {

                    $('#open_mdladdlot').modal('hide');
                    //Swal.fire({
                    //    icon: "success",
                    //    title: "Success!",
                    //    text: "Lot saved!",

                    //});
                    const Toast = Swal.mixin({
                        toast: true,
                        position: "top-start",
                        showConfirmButton: false,
                        timer: 3000,
                        timerProgressBar: true,
                        didOpen: (toast) => {
                            //toast.onmouseenter = Swal.stopTimer;
                            //toast.onmouseleave = Swal.resumeTimer;
                        }
                    });
                    Toast.fire({
                        icon: "success",
                        title: "Lot saved!"
                    });

                    //$('#frm_addlot input[type="text"],input[type="number"]').val('');
                    $('#frm_addlot input[type="text"], input[type="number"], textarea').not('#txt_deki_inspector').val('');
                    //$('#mdl_addlotlbl').modal('hide');

                    $('#frm_addlot').find('input').each(function () {
                        $(this).removeClass('is-valid');
                        $(this).removeClass('is-invalid');
                    });


                    $('#txt_deki_inspector').val(empno);
                    console.log($('#txt_empno').val());
                }



            }
        });


        unload_spinner();

    }

    function update_addlot() {
        load_spinner();
        var url;
        var data;
        var method;

        url = 'index.aspx/update_addlot_func';
        data = JSON.stringify($("#frm_addlot").serializeJSON());
        method = 'POST';

        $.ajax({
            type: method,
            url: url,
            dataType: 'JSON',
            contentType: "application/json; charset=utf-8",
            data: data,
            success: function (response) {


                if (response.d == 'NOEXIST') {
                    Swal.fire({
                        icon: "error",
                        title: "Oops..",
                        text: "Lot not existing!",

                    });

                }

                else if (response.d == 'UPDATED') {

                    $('#open_mdladdlot').modal('hide');
                    Swal.fire({
                        icon: "success",
                        title: "Success!",
                        text: "Lot data updated!",

                    });

                    //$('#frm_addlot input[type="text"],input[type="number"]').val('');
                    $('#frm_addlot input[type="text"], input[type="number"], textarea').not('#txt_deki_inspector').val('');
                    $('#mdl_addlotlbl').modal('hide');

                    $('#frm_addlot').find('input').each(function () {
                        $(this).removeClass('is-valid');
                        $(this).removeClass('is-invalid');
                    });
                }
            }
        });


        unload_spinner();

    }

    function edit_lot_flow() {


        load_spinner();

        var url;
        var data;
        var method;

        url = 'index.aspx/edit_lot_flow';
        data = JSON.stringify($("#frm_editlot").serializeJSON());
        method = 'POST';

        $.ajax({
            type: method,
            url: url,
            dataType: 'JSON',
            contentType: "application/json; charset=utf-8",
            data: data,
            success: function (response) {


                if (response.d == 'success') {
                    Swal.fire({
                        icon: "success",
                        title: "Success",
                        text: "Additional flow added!",

                    });

                } else {
                    Swal.fire({
                        icon: "info",
                        title: "Uh-oh..",
                        text: "Lot can't be saved, lot not found!",

                    });
                }

            }
        });


        unload_spinner();

    }

    var special_devices = [];

    function load_special_devices() {
        $.ajax({
            url: 'load_special_device.aspx',
            dataType: 'json',
            type: 'GET',
            contentType: 'application/json; charset=utf-8',
            success: function (data) {
                special_devices = data;
                //console.log(data);

            }

        });
    }

    var colorMapping = {
        //MRANK
        "SHIPPING": "#ED7806",
        "PNASHI NG": "#ED7806",
        "OS NG": "#1B916E",
        "FT A1 NG": "#0279D1",
        "FT A2 NG": "#002c5f",
        "FT A3 NG": "#bc726f",
        "FT A4 NG": "#973437",
        "FT A5 NG": "#4a213e",
        "TP NG DEKI": "#0e3e1b",
        "TP NG QAT": "#8C386D",
        "TP MECH NG": "#d6613a",
        "3 PCS GOOD": "#ED7806",
        "5 SIDE NG": "#1B916E",
        "BALL SCANNING NG": "#0279D1",
        "FT A1": "#002c5f",
        "FT A2": "#bc726f",
        "FT A3": "#973437",
        "FT A4": "#4a213e",
        "FT A5": "#0e3e1b",
        "FT NG": "#8C386D",
        "FT A1 RETEST": "#002c5f",
        "FT A2 RETEST": "#bc726f",
        "FT A3 RETEST": "#973437",
        "FT A4 RETEST": "#4a213e",
        "FT A5 RETEST": "#0e3e1b",
        "FT RETEST NG": "#d6613a",
        "FT VISUAL": "#ED7806",
        "GOOD SAMPLE": "#1B916E",
        "MANUAL GOOD SAMPLE": "#1B916E",
        "HEAT SINK NG": "#0279D1",
        "LEAD SCAN NG": "#002c5f",
        "MARKER NG": "#bc726f",
        "MARKING NG": "#973437",
        "MECHA TP": "#4a213e",
        "MOLD": "#4a213e",
        "TP NG": "#d6613a",
        "TP VISUAL": "#ED7806",
    };

    var table1;
    function get_all() {
        load_spinner();
        // Check if DataTable instance exists and destroy it
        if ($.fn.DataTable.isDataTable('#mytbl')) {
            $('#mytbl').DataTable().destroy();
        }
        $.ajax({
            url: 'loadalldata.aspx',
            async: false,
            dataType: 'json',
            type: 'POST',
            contentType: 'application/json; charset=utf-8',
            success: function (data) {
                //console.log("mrank tbl: ", data);

                var packages = [...new Set(data.map(item => item.pkg.toUpperCase()))].sort();

                $('#package-filter1').empty().append('<option value="">All Packages</option>');
                packages.forEach(pkg => {
                    $('#package-filter1').append(`<option value="${pkg}">${pkg}</option>`);
                });


                table1 = $('#mytbl').DataTable({
                    pagingType: 'simple_numbers',
                    data: data,
                    /*scrollX: true,*/
                    order: ([5], 'desc'),
                    columns: [
                        {
                            title: "QAT Status",
                            data: "status",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },
                        {
                            title: "Keep Sample",
                            data: "keepsample",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },
                        {
                            title: "Lot Number",
                            data: "lotnumber",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },
                        {
                            title: "Lot Type",
                            data: "lot_type",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },
                        {
                            title: "Package",
                            data: "pkg",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },
                        {
                            title: "Device",
                            data: "device",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },
                        { title: "Created By", data: "proceedby" },
                        { title: "Date Added", data: "dateadded" },
                        { title: "Date Updated", data: "dateupdated" },

                        {
                            title: "QAT",
                            data: function (row, type, set, meta) {
                                return row.lotnumber + " " + row.keepsample;
                            },
                            render: function (data, type, row, meta) {
                                return '<div class="dropdown">' +
                                    '<button class="btn dropdown-toggle" style="color:white;background-color:#26648E" onclick="load_lot_status(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')" type="button" data-bs-toggle="dropdown" aria-expanded="false"><i class="fa fa-pen-to-square"></i></button>' +
                                    '<ul class="dropdown-menu" aria-labelledby="dropdownMenuButton">' +
                                    '<li><button type="button" class="dropdown-item my-btn-1" id="btn_show_pinshi_mdl" onclick="get_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit Pnashi NG</button></li>' +
                                    '<li><button type="button" class="dropdown-item my-btn-2" id="btn_show_ong_mdl" onclick="get_ong_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit OS NG</button></li>' +
                                    '<li><button type="button" class="dropdown-item my-btn-3" id="btn_show_ft_a1_mdl" onclick="get_ft_a1_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit FT A1 NG</button></li>' +
                                    '<li><button type="button" class="dropdown-item my-btn-4" id="btn_show_ft_a2_mdl" onclick="get_ft_a2_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit FT A2 NG</button></li>' +
                                    '<li><button type="button" class="dropdown-item my-btn-5" id="btn_show_ft_a3_mdl" onclick="get_ft_a3_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit FT A3 NG</button></li>' +
                                    '<li><button type="button" class="dropdown-item my-btn-6" id="btn_show_ft_a4_mdl" onclick="get_ft_a4_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit FT A4 NG</button></li>' +
                                    '<li><button type="button" class="dropdown-item my-btn-7" id="btn_show_ft_a5_mdl" onclick="get_ft_a5_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit FT A5 NG</button></li>' +
                                    '<li><button type="button" class="dropdown-item my-btn-8" id="btn_show_tpng1_mdl" onclick="get_tp1_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit TP NG DEKI</button></li>' +
                                    '<li><button type="button" class="dropdown-item my-btn-9" id="btn_show_tpng_mdl" onclick="get_tp_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit TP NG with QAT</button></li>' +
                                    '<li><button type="button" class="dropdown-item my-btn-10" id="btn_show_tpng_mecha_mdl" onclick="get_tpm_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit TP MECHA</button></li>' +
                                    '</div>';
                            }
                        },

                        {
                            title: "PREVIEW",
                            data: function (row, type, set, meta) {
                                return row.lotnumber + " " + row.keepsample;
                            },
                            render: function (data, type, row, meta) {
                                return '<div class="dropdown">' +
                                    '<button class="btn dropdown-toggle" style="color:white;background-color:#26648E" onclick="load_lot_status(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')" type="button" data-bs-toggle="dropdown" aria-expanded="false"><i class="fa fa-file-pdf"></i></button>' +
                                    '<ul class="dropdown-menu">' +
                                    '<li><a class="dropdown-item my-btn-1" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'pnashi\')">View Pnashi NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-2" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'osng\')">View OS NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-3" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'fta1\')">View FT A1 NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-4" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'fta2\')">View FT A2 NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-5" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'fta3\')">View FT A3 NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-6" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'fta4\')">View FT A4 NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-7" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'fta5\')">View FT A5 NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-8"  >View TP NG DEKI</a></li>' +
                                    '<li><a class="dropdown-item my-btn-9"  >View TP NG with QAT</a></li>' +
                                    '<li><a class="dropdown-item my-btn-10" >View TP MECHA</a></li>' +
                                    '</div>';
                            }
                        }
                    ],



                    createdRow: function (row, data, dataIndex) {
                        var statusText = data.status;
                        if (colorMapping.hasOwnProperty(statusText)) {
                            var cell = $('td', row).eq(0);
                            var color = colorMapping[statusText];
                            var span = $('<span>').text(statusText).css({
                                'display': 'inline-block',
                                'padding': '5px 10px',
                                'border-radius': '20px',
                                'background-color': color,
                                'color': 'white',
                                'font-weight': 'bold',
                                'white-space': 'nowrap',
                                'width': '100%',
                                'text-align': 'center',
                            });

                            cell.empty().append(span);
                        }

                        var ks = data.keepsample;
                        if (colorMapping.hasOwnProperty(ks)) {
                            var cell = $('td', row).eq(1);
                            var color = colorMapping[ks];
                            var span = $('<span>').text(ks).css({
                                'display': 'inline-block',
                                'padding': '5px 10px',
                                'border-radius': '20px',
                                'background-color': color,
                                'color': 'white',
                                'font-weight': 'bold',
                                'white-space': 'nowrap',
                                'width': '100%',
                                'text-align': 'center',
                            });

                            cell.empty().append(span);
                        }

                        var cleaned_devices = special_devices.map(function (item) {
                            return item.device.replace(/\s+/g, '').toUpperCase(); // Convert to uppercase
                        });

                        var devicetext = data.device.replace(/\s+/g, '').toUpperCase(); // Clean and convert to uppercase

                        if (cleaned_devices.includes(devicetext)) { // No need to convert again, already uppercase
                            //console.log("device text: ", devicetext, ": ", cleaned_devices.includes(devicetext));
                            var cell = $('td', row).eq(4); // Adjust the cell index as needed

                            var span = $('<span>').text(devicetext).css({
                                'display': 'inline-block',
                                'padding': '5px 10px',
                                'border-radius': '20px',
                                'background-color': 'blue',
                                'color': 'white',
                                'font-weight': 'bold',
                                'white-space': 'nowrap',
                                'width': '100%',
                                'text-align': 'center',
                            }).addClass('blinking');

                            cell.empty().append(span);
                        }
                    }
                });



                // Filter functionality for the package dropdown
            /*    $('#package-filter1').on('change', function () {
                    var selectedPackage = this.value;
                    table1.column(3).search(selectedPackage).draw();

                    // Update the device dropdown based on the filtered table data and sort them
                    var filteredData = table1.rows({ search: 'applied' }).data().toArray();
                    var devices = [...new Set(filteredData.map(item => item.device.toUpperCase()))].sort();

                    $('#device-filter1').empty().append('<option value="">All Devices</option>');
                    devices.forEach(device => {
                        $('#device-filter1').append(`<option value="${device}">${device}</option>`);
                    });
                });*/




                $('#package-filter1').on('change', function () {
                    var selectedPackage = this.value;
                    console.log("Selected Package: ", selectedPackage);

                    // Ensure the correct column index for "Package"
                    var packageColumnIndex = 4; // Adjust this index based on your DataTable configuration

                    table1.column(packageColumnIndex).search(selectedPackage).draw();

                    // Update the device dropdown based on the filtered table data and sort them
                    var filteredData = table1.rows({ search: 'applied' }).data().toArray();
                    console.log("Filtered Data: ", filteredData);

                    var devices = [...new Set(filteredData.map(item => item.device.toUpperCase()))].sort();

                    $('#device-filter1').empty().append('<option value="">All Devices</option>');
                    devices.forEach(device => {
                        $('#device-filter1').append(`<option value="${device}">${device}</option>`);
                    });
                });

                // Filter functionality for the device dropdown
                $('#device-filter1').on('change', function () {
                    var selectedDevice = this.value;
                    console.log("Selected Device: ", selectedDevice);

                    // Ensure the correct column index for "Device"
                    var deviceColumnIndex = 5; // Adjust this index based on your DataTable configuration

                    table1.column(deviceColumnIndex).search(selectedDevice).draw();
                });



                $('#txt_lotslipqr_search').on('input', function () {
                    this.value = this.value.toUpperCase();
                    $('#clear-search').toggle(this.value.length > 0);
                });

                $('#txt_lotslipqr_search').on('keypress', function (event) {
                    if (event.which === 13) {
                        var lotqrdata = $(this).val();
                        var lotno;

                        if (lotqrdata.length === 252) {
                            lotno = lotqrdata.substring(30, 40);
                        } else if (lotqrdata.length === 50) {
                            lotno = lotqrdata.substring(20, 30);
                        } else if (lotqrdata.length === 10) {
                            lotno = lotqrdata.substring(0, 10);
                        } else {

                            return;
                        }

                        $("#txt_lotslipqr_search").val(lotno);
                        table1.column(2).search(lotno).draw();
                    }
                });

                $('#clear-search').on('click', function () {
                    $('#txt_lotslipqr_search').val('').trigger('input');
                    table1.search('').columns().search('').draw();
                });

            },
            error: function (xhr, status, error) {
                console.error('Error fetching data:', error);
                Swal.fire({
                    icon: "error",
                    title: "Error Occured!",
                    text: error,
                });
                // Handle error scenario
            }
        });

        unload_spinner();

    }

    var table;
    function get_all_normal() {

        load_spinner();





        // Check if DataTable instance exists and destroy it
        if ($.fn.DataTable.isDataTable('#mytbl4')) {
            $('#mytbl4').DataTable().destroy();
        }


        $.ajax({
            url: 'loadalldata_normal.aspx',
            dataType: 'json',
            type: 'POST',
            contentType: 'application/json; charset=utf-8',
            success: function (data) {
                //console.log("NORAML :", data);

                var packages = [...new Set(data.map(item => item.pkg.toUpperCase()))].sort();
                $('#package-filter').empty().append('<option value="">All Packages</option>');
                packages.forEach(pkg => {
                    $('#package-filter').append(`<option value="${pkg}">${pkg}</option>`);
                });


                table = $('#mytbl4').DataTable({
                    pagingType: 'simple_numbers',
                    data: data,
                    /*scrollX: true,*/
                    order: ([5], 'desc'),
                    columns: [
                        {
                            title: "Keep Sampling",
                            data: "deki_keepsampling",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },
                        {
                            title: "Lot Number",
                            data: "lotnumber",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },
                        {
                            title: "Lot Type",
                            data: "lot_type",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },
                        {
                            title: "Package",
                            data: "pkg",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },
                        {
                            title: "Device",
                            data: "device",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },
                        {
                            title: "Created By",
                            data: "proceedby",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },
                        {
                            title: "With Feedback?",
                            data: "withfeedback",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },
                        {
                            title: "Ks Qty",
                            data: null,
                            render: function (data, type, row) {
                                return row.qty;
                            }
                        },
                        {
                            title: "Pn/N",
                            data: null,
                            render: function (data, type, row) {
                                return row.pn + "/" + row.n;
                            }
                        },
                        {
                            title: "Remarks",
                            data: "remarks",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },

                        { title: "Date Added", data: "dateadded" },
                        {
                            title: "Location",
                            data: "dateupdated",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },

                        {
                            title: "DEKI",
                            data: function (row, type, set, meta) {
                                //console.log(row.lotnumber + " " + row.deki_keepsampling);
                                return row.lotnumber + " " + row.deki_keepsampling;
                            },
                            render: function (data, type, row, meta) {

                                return '<button class="btn edit-btn-deki" style="color:white;background-color:#26648E" onclick="get_deki_data(\'' + row.lotnumber + '\', \'' + row.deki_keepsampling + '\')" type="button"><i class="fa fa-pen-to-square"></i></button>';

                            }
                        }

                    ],

                    createdRow: function (row, data, dataIndex) {
                        var statusText = data.deki_keepsampling;
                        if (colorMapping.hasOwnProperty(statusText)) {
                            var cell = $('td', row).eq(0);
                            var color = colorMapping[statusText];
                            var span = $('<span>').text(statusText).css({
                                'display': 'inline-block',
                                'padding': '5px 10px',
                                'border-radius': '20px',
                                'background-color': color,
                                'color': 'white',
                                'font-weight': 'bold',
                                'white-space': 'nowrap',
                                'width': '100%',
                                'text-align': 'center',
                            });

                            cell.empty().append(span);
                        }

                        var cleaned_devices = special_devices.map(function (item) {
                            return item.device.replace(/\s+/g, '');
                        });

                        var devicetext = data.device.replace(/\s+/g, ''); // Clean the device text

                        if (cleaned_devices.includes(devicetext)) {
                            //console.log("device text: ", devicetext, ": ", cleaned_devices.includes(devicetext));
                            var cell = $('td', row).eq(4); // Adjust the cell index as needed

                            var span = $('<span>').text(devicetext).css({
                                'display': 'inline-block',
                                'padding': '5px 10px',
                                'border-radius': '20px',
                                'background-color': 'blue',
                                'color': 'white',
                                'font-weight': 'bold',
                                'white-space': 'nowrap',
                                'width': '100%',
                                'text-align': 'center',
                                /* });*/
                            }).addClass('blinking');

                            cell.empty().append(span);
                        }
                        if (isdisabled === "yes") {
                            var cell = $('td', row).eq(8);
                            var button = cell.find('.edit-btn-deki');
                            button.addClass('disabled').prop('disabled', true);

                        }


                    }
                });

                // Filter functionality for the package dropdown
                $('#package-filter').on('change', function () {
                    var selectedPackage = this.value;
                    table.column(3).search(selectedPackage).draw();

                    // Update the device dropdown based on the filtered table data and sort them
                    var filteredData = table.rows({ search: 'applied' }).data().toArray();
                    var devices = [...new Set(filteredData.map(item => item.device.toUpperCase()))].sort();

                    $('#device-filter').empty().append('<option value="">All Devices</option>');
                    devices.forEach(device => {
                        $('#device-filter').append(`<option value="${device}">${device}</option>`);
                    });
                });

                // Filter functionality for the device dropdown
                $('#device-filter').on('change', function () {
                    var selectedDevice = this.value;
                    table.column(4).search(selectedDevice).draw();
                });

                $('#lottype-filter').on('change', function () {
                    var lottype = this.value;
                    //console.log('Selected Lot Type:', lottype); // Debugging statement
                    table.column(2).search(lottype).draw();
                });

                $('#txt_lotslipqr_search1').on('input', function () {
                    this.value = this.value.toUpperCase();
                    $('#clear-search2').toggle(this.value.length > 0);
                });

                $('#txt_lotslipqr_search1').on('keypress', function (event) {
                    if (event.which === 13) {
                        var lotqrdata = $(this).val();
                        var lotno;

                        if (lotqrdata.length === 252) {
                            lotno = lotqrdata.substring(30, 40);
                        } else if (lotqrdata.length === 50) {
                            lotno = lotqrdata.substring(20, 30);
                        } else if (lotqrdata.length === 10) {
                            lotno = lotqrdata.substring(0, 10);
                        } else {

                            return;
                        }

                        $("#txt_lotslipqr_search1").val(lotno);
                        table.column(1).search(lotno).draw();
                    }
                });

                $('#clear-search2').on('click', function () {
                    $('#txt_lotslipqr_search1').val('').trigger('input');
                    table.search('').columns().search('').draw();
                });

            },
            error: function (xhr, status, error) {
                console.error('Error fetching data:', error);
                Swal.fire({
                    icon: "error",
                    title: "Error Occured!",
                    text: error,
                });
                // Handle error scenario
            }
        });

        unload_spinner();

    }

    function edit_flow_form(param_lotno) {


        var url;
        var data;
        var method;

        url = 'index.aspx/get_flow_func';
        data = JSON.stringify({ lotnumber: param_lotno });
        method = 'POST';

        $.ajax({
            type: method,
            url: url,
            dataType: 'JSON',
            contentType: "application/json; charset=utf-8",
            data: data,
            success: function (response) {
                if (response.d === null) {
                    $('#txt_lotno_edit').val('');
                    Swal.fire({
                        icon: "info",
                        title: "Uh-oh..",
                        text: "No lot found!",

                    });
                } else {
                    //console.log(param_lotno);
                    $('#txt_lotno_edit').val(param_lotno);




                    if (response.d[0].pnashing === 'true') {
                        $('#p_checkbox_edit').prop("checked", true).prop("disabled", true);
                    } else {
                        $('#p_checkbox_edit').prop("checked", false).prop("disabled", false);
                    }

                    if (response.d[0].osng === 'true') {
                        $('#os_checkbox_edit').prop("checked", true).prop("disabled", true);
                    } else {
                        $('#os_checkbox_edit').prop("checked", false).prop("disabled", false);
                    }

                    if (response.d[0].fta1ng === 'true') {
                        $('#fta1_checkbox_edit').prop("checked", true).prop("disabled", true);
                    } else {
                        $('#fta1_checkbox_edit').prop("checked", false).prop("disabled", false);
                    }

                    if (response.d[0].fta2ng === 'true') {
                        $('#fta2_checkbox_edit').prop("checked", true).prop("disabled", true);
                    } else {
                        $('#fta2_checkbox_edit').prop("checked", false).prop("disabled", false);
                    }

                    if (response.d[0].fta3ng === 'true') {
                        $('#fta3_checkbox_edit').prop("checked", true).prop("disabled", true);
                    } else {
                        $('#fta3_checkbox_edit').prop("checked", false).prop("disabled", false);
                    }

                    if (response.d[0].fta4ng === 'true') {
                        $('#fta4_checkbox_edit').prop("checked", true).prop("disabled", true);
                    } else {
                        $('#fta4_checkbox_edit').prop("checked", false).prop("disabled", false);
                    }

                    if (response.d[0].fta5ng === 'true') {
                        $('#fta5_checkbox_edit').prop("checked", true).prop("disabled", true);
                    } else {
                        $('#fta5_checkbox_edit').prop("checked", false).prop("disabled", false);
                    }




                    if (response.d[0].tpng === 'false' && response.d[0].tpng1 === 'true') {
                        $('#tp_checkbox_edit').prop("checked", true).prop("disabled", true);
                        $('#tp_checkbox_t11_edit').prop("checked", false).prop("disabled", true);

                    } else if (response.d[0].tpng === 'true' && response.d[0].tpng1 === 'false') {
                        $('#tp_checkbox_t11_edit').prop("checked", true).prop("disabled", true);
                        $('#tp_checkbox_edit').prop("checked", false).prop("disabled", true);
                    } else {
                        $('#tp_checkbox_edit').prop("disabled", false).prop("checked", false);
                        $('#tp_checkbox_t11_edit').prop("disabled", false).prop("checked", false);
                    }



                    if (response.d[0].tpmng === 'true') {
                        $('#tp_m_checkbox_edit').prop("checked", true).prop("disabled", true);
                    } else {
                        $('#tp_m_checkbox_edit').prop("checked", false).prop("disabled", false);
                    }

                    Swal.fire({
                        icon: "success",
                        title: "Lot Found :)",
                        text: "Please select forms that needs to be filled. you can select multiple checkbox, click 'Add' if you're done.",

                    });

                }

            }
        });


        if (!fname && !lname) {
            Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!",

            });
        }
        else {
            $('#mdl_editlotlbl').modal('show');



        }







    }

    function get_lot_status() {
        load_spinner();





        // Check if DataTable instance exists and destroy it
        if ($.fn.DataTable.isDataTable('#mytbl1')) {
            $('#mytbl1').DataTable().destroy();
        }


        $.ajax({
            url: 'load_lotstatus.aspx',
            dataType: 'json',
            type: 'GET',
            contentType: 'application/json; charset=utf-8',
            success: function (data) {
                //console.log(data);

                $('#mytbl1').DataTable({
                    pagingType: 'simple_numbers',
                    data: data,
                    scrollX: true,
                    order: ([5], 'desc'),
                    columns: [
                        {
                            title: "Status",
                            data: "status",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },
                        {
                            title: "Lotnumber",
                            data: "lotnumber",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },
                        {
                            title: "Device",
                            data: "device",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },
                        { title: "Lot Type", data: "lot_type" },
                        { title: "DateAdded", data: "dateadded" },
                        { title: "PNASHING", data: "PNASHING" },
                        { title: "OSNG", data: "OSNG" },

                        { title: "FTA1 NG", data: "FT_A1_NG" },
                        { title: "FTA2 NG", data: "FT_A2_NG" },
                        { title: "FTA3 NG", data: "FT_A3_NG" },
                        { title: "FTA4 NG", data: "FT_A4_NG" },
                        { title: "FTA5 NG", data: "FT_A5_NG" },

                        { title: "TPNG DEKI Only", data: "TP_NG_DEKI_ONLY" },
                        { title: "TPNG With QAT", data: "TP_NG_WITH_QAT" },
                        { title: "TP MECHA NG", data: "TP_M_NG" },

                        //{
                        //    title: "QAT",
                        //    data: function (row, type, set, meta) {
                        //        return row.lotnumber + " " + row.keepsample;
                        //    },
                        //    render: function (data, type, row, meta) {
                        //        return '<div class="dropdown">' +
                        //            '<button class="btn dropdown-toggle" style="color:white;background-color:#26648E" onclick="load_lot_status(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')" type="button" data-bs-toggle="dropdown" aria-expanded="false"><i class="fa fa-pen-to-square"></i></button>' +
                        //            '<ul class="dropdown-menu" aria-labelledby="dropdownMenuButton">' +
                        //            '<li><button type="button" class="dropdown-item my-btn-1" id="btn_show_pinshi_mdl" onclick="get_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit Pnashi NG</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-2" id="btn_show_ong_mdl" onclick="get_ong_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit OS NG</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-3" id="btn_show_ft_a1_mdl" onclick="get_ft_a1_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit FT A1 NG</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-4" id="btn_show_ft_a2_mdl" onclick="get_ft_a2_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit FT A2 NG</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-5" id="btn_show_ft_a3_mdl" onclick="get_ft_a3_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit FT A3 NG</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-6" id="btn_show_ft_a4_mdl" onclick="get_ft_a4_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit FT A4 NG</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-7" id="btn_show_ft_a5_mdl" onclick="get_ft_a5_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit FT A5 NG</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-8" id="btn_show_tpng1_mdl" onclick="get_tp1_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit TP NG DEKI</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-9" id="btn_show_tpng_mdl" onclick="get_tp_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit TP NG with QAT</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-10" id="btn_show_tpng_mecha_mdl" onclick="get_tpm_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit TP MECHA</button></li>' +
                        //            '</div>';
                        //    }
                        //},

                        {
                            title: "PREVIEW",
                            data: function (row, type, set, meta) {
                                return row.lotnumber + " " + row.keepsample;
                            },
                            render: function (data, type, row, meta) {
                                return '<div class="dropdown">' +
                                    '<button class="btn dropdown-toggle" style="color:white;background-color:#26648E" onclick="load_lot_status(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')" type="button" data-bs-toggle="dropdown" aria-expanded="false"><i class="fa fa-file-pdf"></i></button>' +
                                    '<ul class="dropdown-menu">' +
                                    '<li><a class="dropdown-item my-btn-1" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'pnashi\')">View Pnashi NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-2" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'osng\')">View OS NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-3" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'fta1\')">View FT A1 NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-4" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'fta2\')">View FT A2 NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-5" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'fta3\')">View FT A3 NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-6" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'fta4\')">View FT A4 NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-7" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'fta5\')">View FT A5 NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-8"  >View TP NG DEKI</a></li>' +
                                    '<li><a class="dropdown-item my-btn-9"  >View TP NG with QAT</a></li>' +
                                    '<li><a class="dropdown-item my-btn-10" >View TP MECHA</a></li>' +
                                    '</div>';
                            }
                        }


                    ],

                    createdRow: function (row, data, dataIndex) {

                        var statusText = data.status;
                        if (colorMapping.hasOwnProperty(statusText)) {
                            var cell = $('td', row).eq(0);
                            var color = colorMapping[statusText];
                            var span = $('<span>').text(statusText).css({
                                'display': 'inline-block',
                                'padding': '5px 10px',
                                'border-radius': '20px',
                                'background-color': color,
                                'color': 'white',
                                'font-weight': 'bold',
                                'white-space': 'nowrap',
                                'width': '100%',
                                'text-align': 'center',
                            });

                            cell.empty().append(span);
                        }

                        var cleaned_devices = special_devices.map(function (item) {
                            return item.device.replace(/\s+/g, '');
                        });

                        var devicetext = data.device.replace(/\s+/g, ''); // Clean the device text

                        if (cleaned_devices.includes(devicetext)) {
                            //console.log("device text: ", devicetext, ": ", cleaned_devices.includes(devicetext));
                            var cell = $('td', row).eq(2); // Adjust the cell index as needed

                            var span = $('<span>').text(devicetext).css({
                                'display': 'inline-block',
                                'padding': '5px 10px',
                                'border-radius': '20px',
                                'background-color': 'blue',
                                'color': 'white',
                                'font-weight': 'bold',
                                'white-space': 'nowrap',
                                'width': '100%',
                                'text-align': 'center',
                            }).addClass('blinking');
                            //}).addClass('blinking');

                            cell.empty().append(span);
                        }

                        // Iterate through each cell in the row
                        $('td', row).each(function (colIndex) {
                            var cellValue = $(this).text().trim();

                            if (cellValue === 'N/A') {
                                $(this).html('<i class="fa fa-minus" style="color:black; font-size: 200%"></i>');
                            }

                            if (cellValue === 'DONE-GREEN') {
                                $(this).html('<i class="fa-solid fa-circle" style="color:darkgreen; font-size: 200%"></i>');
                            }
                            if (cellValue === 'DONE-RED') {
                                $(this).html('<i class="fa-solid fa-circle" style="color:crimson; font-size: 200%"></i>');
                            }

                            if (cellValue === 'PENDING') {
                                $(this).html('<i class="fa-solid fa-circle-half-stroke" style="color:rgb(237, 120, 6); font-size: 200%"></i>');
                            }
                        });
                    }

                });


            },
            error: function (xhr, status, error) {
                console.error('Error fetching data:', error);
                Swal.fire({
                    icon: "error",
                    title: "Error Occured!",
                    text: error,
                });
                // Handle error scenario
            }
        });

        unload_spinner();

    }

    function get_lot_status_DONE() {
        load_spinner();




        // Check if DataTable instance exists and destroy it
        if ($.fn.DataTable.isDataTable('#mytbl2')) {
            $('#mytbl2').DataTable().destroy();
        }


        $.ajax({
            url: 'loadalldata_done.aspx',
            dataType: 'json',
            type: 'GET',
            contentType: 'application/json; charset=utf-8',
            success: function (data) {
                //console.log(data);

                $('#mytbl2').DataTable({
                    pagingType: 'simple_numbers',
                    data: data,
                    scrollX: true,
                    order: ([5], 'desc'),
                    columns: [
                        {
                            title: "Status",
                            data: "status",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },
                        {
                            title: "Lotnumber",
                            data: "lotnumber",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },
                        {
                            title: "Device",
                            data: "device",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },
                        { title: "Lot Type", data: "lot_type" },
                        { title: "DateAdded", data: "dateadded" },
                        { title: "PNASHING", data: "PNASHING" },
                        { title: "OSNG", data: "OSNG" },

                        { title: "FTA1 NG", data: "FT_A1_NG" },
                        { title: "FTA2 NG", data: "FT_A2_NG" },
                        { title: "FTA3 NG", data: "FT_A3_NG" },
                        { title: "FTA4 NG", data: "FT_A4_NG" },
                        { title: "FTA5 NG", data: "FT_A5_NG" },

                        { title: "TPNG DEKI Only", data: "TP_NG_DEKI_ONLY" },
                        { title: "TPNG With QAT", data: "TP_NG_WITH_QAT" },
                        { title: "TP MECHA NG", data: "TP_M_NG" },


                        {
                            title: "SH",
                            data: "lotnumber",
                            render: function (data, type, row, meta) {
                                return '<button type="button" class="btn" id="btn_edit_qty" style="color:white;background-color:#26648E;white-space:nowrap" onclick="edit_qty_form(\'' + data + '\')"><i class="fa-regular fa-square-plus"></i></button>';
                            }
                        },

                        //{
                        //    title: "QAT",
                        //    data: function (row, type, set, meta) {
                        //        return row.lotnumber + " " + row.keepsample;
                        //    },
                        //    render: function (data, type, row, meta) {
                        //        return '<div class="dropdown">' +
                        //            '<button class="btn dropdown-toggle" style="color:white;background-color:#26648E" onclick="load_lot_status(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')" type="button" data-bs-toggle="dropdown" aria-expanded="false"><i class="fa fa-pen-to-square"></i></button>' +
                        //            '<ul class="dropdown-menu" aria-labelledby="dropdownMenuButton">' +
                        //            '<li><button type="button" class="dropdown-item my-btn-1" id="btn_show_pinshi_mdl" onclick="get_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit Pnashi NG</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-2" id="btn_show_ong_mdl" onclick="get_ong_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit OS NG</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-3" id="btn_show_ft_a1_mdl" onclick="get_ft_a1_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit FT A1 NG</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-4" id="btn_show_ft_a2_mdl" onclick="get_ft_a2_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit FT A2 NG</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-5" id="btn_show_ft_a3_mdl" onclick="get_ft_a3_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit FT A3 NG</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-6" id="btn_show_ft_a4_mdl" onclick="get_ft_a4_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit FT A4 NG</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-7" id="btn_show_ft_a5_mdl" onclick="get_ft_a5_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit FT A5 NG</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-8" id="btn_show_tpng1_mdl" onclick="get_tp1_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit TP NG DEKI</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-9" id="btn_show_tpng_mdl" onclick="get_tp_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit TP NG with QAT</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-10" id="btn_show_tpng_mecha_mdl" onclick="get_tpm_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit TP MECHA</button></li>' +
                        //            '</div>';
                        //    }
                        //},

                        {
                            title: "PREVIEW",
                            data: function (row, type, set, meta) {
                                return row.lotnumber + " " + row.keepsample;
                            },
                            render: function (data, type, row, meta) {
                                return '<div class="dropdown">' +
                                    '<button class="btn dropdown-toggle" style="color:white;background-color:#26648E" onclick="load_lot_status(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')" type="button" data-bs-toggle="dropdown" aria-expanded="false"><i class="fa fa-file-pdf"></i></button>' +
                                    '<ul class="dropdown-menu">' +
                                    '<li><a class="dropdown-item my-btn-1" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'pnashi\')">View Pnashi NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-2" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'osng\')">View OS NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-3" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'fta1\')">View FT A1 NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-4" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'fta2\')">View FT A2 NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-5" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'fta3\')">View FT A3 NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-6" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'fta4\')">View FT A4 NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-7" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'fta5\')">View FT A5 NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-8"  >View TP NG DEKI</a></li>' +
                                    '<li><a class="dropdown-item my-btn-9"  >View TP NG with QAT</a></li>' +
                                    '<li><a class="dropdown-item my-btn-10" >View TP MECHA</a></li>' +
                                    '</div>';
                            }
                        }


                    ],

                    createdRow: function (row, data, dataIndex) {

                        var statusText = data.status;
                        if (colorMapping.hasOwnProperty(statusText)) {
                            var cell = $('td', row).eq(0);
                            var color = colorMapping[statusText];
                            var span = $('<span>').text(statusText).css({
                                'display': 'inline-block',
                                'padding': '5px 10px',
                                'border-radius': '20px',
                                'background-color': color,
                                'color': 'white',
                                'font-weight': 'bold',
                                'white-space': 'nowrap',
                                'width': '100%',
                                'text-align': 'center',
                            });

                            cell.empty().append(span);
                        }
                        var cleaned_devices = special_devices.map(function (item) {
                            return item.device.replace(/\s+/g, '');
                        });

                        var devicetext = data.device.replace(/\s+/g, ''); // Clean the device text

                        if (cleaned_devices.includes(devicetext)) {
                            //console.log("device text: ", devicetext, ": ", cleaned_devices.includes(devicetext));
                            var cell = $('td', row).eq(2); // Adjust the cell index as needed

                            var span = $('<span>').text(devicetext).css({
                                'display': 'inline-block',
                                'padding': '5px 10px',
                                'border-radius': '20px',
                                'background-color': 'blue',
                                'color': 'white',
                                'font-weight': 'bold',
                                'white-space': 'nowrap',
                                'width': '100%',
                                'text-align': 'center',
                            }).addClass('blinking');
                            //}).addClass('blinking');

                            cell.empty().append(span);
                        }
                        // Iterate through each cell in the row
                        $('td', row).each(function (colIndex) {
                            var cellValue = $(this).text().trim();

                            if (cellValue === 'N/A') {
                                $(this).html('<i class="fa fa-minus" style="color:black; font-size: 200%"></i>');
                            }

                            if (cellValue === 'DONE-GREEN') {
                                $(this).html('<i class="fa-solid fa-circle" style="color:darkgreen; font-size: 200%"></i>');
                            }
                            if (cellValue === 'DONE-RED') {
                                $(this).html('<i class="fa-solid fa-circle" style="color:crimson; font-size: 200%"></i>');
                            }

                            if (cellValue === 'PENDING') {
                                $(this).html('<i class="fa-solid fa-circle-half-stroke" style="color:rgb(237, 120, 6); font-size: 200%"></i>');
                            }
                        });
                    }

                });


            },
            error: function (xhr, status, error) {
                console.error('Error fetching data:', error);
                Swal.fire({
                    icon: "error",
                    title: "Error Occured!",
                    text: error,
                });
                // Handle error scenario
            }
        });

        unload_spinner();

    }

    $('#open_mdlshipping').click(function () {

        get_shipping_status();


    });

    function get_shipping_status() {
        load_spinner();




        // Check if DataTable instance exists and destroy it
        if ($.fn.DataTable.isDataTable('#mytbl3')) {
            $('#mytbl3').DataTable().destroy();
        }


        $.ajax({
            url: 'loadshipping.aspx',
            dataType: 'json',
            type: 'GET',
            contentType: 'application/json; charset=utf-8',
            success: function (data) {
                //console.log(data);

                $('#mytbl3').DataTable({
                    pagingType: 'simple_numbers',
                    data: data,
                    scrollX: true,
                    order: ([5], 'desc'),
                    columns: [
                        {
                            title: "Status",
                            data: "status"
                        },
                        {
                            title: "Lotnumber",
                            data: "lotnumber",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },
                        {
                            title: "Device",
                            data: "device",
                            render: function (data, type, row) {
                                return data.toUpperCase();
                            }
                        },
                        { title: "Lot Type", data: "lot_type" },
                        { title: "DateAdded", data: "dateadded" },
                        { title: "PNASHING", data: "PNASHING" },
                        { title: "OSNG", data: "OSNG" },

                        { title: "FTA1 NG", data: "FT_A1_NG" },
                        { title: "FTA2 NG", data: "FT_A2_NG" },
                        { title: "FTA3 NG", data: "FT_A3_NG" },
                        { title: "FTA4 NG", data: "FT_A4_NG" },
                        { title: "FTA5 NG", data: "FT_A5_NG" },

                        { title: "TPNG DEKI Only", data: "TP_NG_DEKI_ONLY" },
                        { title: "TPNG With QAT", data: "TP_NG_WITH_QAT" },
                        { title: "TP MECHA NG", data: "TP_M_NG" },
                        //{
                        //    title: "QAT",
                        //    data: function (row, type, set, meta) {
                        //        return row.lotnumber + " " + row.keepsample;
                        //    },
                        //    render: function (data, type, row, meta) {
                        //        return '<div class="dropdown">' +
                        //            '<button class="btn dropdown-toggle" style="color:white;background-color:#26648E" onclick="load_lot_status(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')" type="button" data-bs-toggle="dropdown" aria-expanded="false"><i class="fa fa-pen-to-square"></i></button>' +
                        //            '<ul class="dropdown-menu" aria-labelledby="dropdownMenuButton">' +
                        //            '<li><button type="button" class="dropdown-item my-btn-1" id="btn_show_pinshi_mdl" onclick="get_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit Pnashi NG</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-2" id="btn_show_ong_mdl" onclick="get_ong_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit OS NG</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-3" id="btn_show_ft_a1_mdl" onclick="get_ft_a1_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit FT A1 NG</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-4" id="btn_show_ft_a2_mdl" onclick="get_ft_a2_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit FT A2 NG</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-5" id="btn_show_ft_a3_mdl" onclick="get_ft_a3_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit FT A3 NG</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-6" id="btn_show_ft_a4_mdl" onclick="get_ft_a4_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit FT A4 NG</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-7" id="btn_show_ft_a5_mdl" onclick="get_ft_a5_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit FT A5 NG</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-8" id="btn_show_tpng1_mdl" onclick="get_tp1_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit TP NG DEKI</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-9" id="btn_show_tpng_mdl" onclick="get_tp_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit TP NG with QAT</button></li>' +
                        //            '<li><button type="button" class="dropdown-item my-btn-10" id="btn_show_tpng_mecha_mdl" onclick="get_tpm_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')">Edit TP MECHA</button></li>' +
                        //            '</div>';
                        //    }
                        //},

                        {
                            title: "PREVIEW",
                            data: function (row, type, set, meta) {
                                return row.lotnumber + " " + row.keepsample;
                            },
                            render: function (data, type, row, meta) {
                                return '<div class="dropdown">' +
                                    '<button class="btn dropdown-toggle" style="color:white;background-color:#26648E" onclick="load_lot_status(\'' + row.lotnumber + '\', \'' + row.keepsample + '\')" type="button" data-bs-toggle="dropdown" aria-expanded="false"><i class="fa fa-file-pdf"></i></button>' +
                                    '<ul class="dropdown-menu">' +
                                    '<li><a class="dropdown-item my-btn-1" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'pnashi\')">View Pnashi NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-2" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'osng\')">View OS NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-3" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'fta1\')">View FT A1 NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-4" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'fta2\')">View FT A2 NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-5" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'fta3\')">View FT A3 NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-6" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'fta4\')">View FT A4 NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-7" onclick="view_pnashi_data(\'' + row.lotnumber + '\', \'' + row.keepsample + '\',\'fta5\')">View FT A5 NG</a></li>' +
                                    '<li><a class="dropdown-item my-btn-8"  >View TP NG DEKI</a></li>' +
                                    '<li><a class="dropdown-item my-btn-9"  >View TP NG with QAT</a></li>' +
                                    '<li><a class="dropdown-item my-btn-10" >View TP MECHA</a></li>' +
                                    '</div>';
                            }
                        }
                    ],

                    createdRow: function (row, data, dataIndex) {

                        var statusText = data.status;
                        if (colorMapping.hasOwnProperty(statusText)) {
                            var cell = $('td', row).eq(0);
                            var color = colorMapping[statusText];
                            var span = $('<span>').text(statusText).css({
                                'display': 'inline-block',
                                'padding': '5px 10px',
                                'border-radius': '20px',
                                'background-color': color,
                                'color': 'white',
                                'font-weight': 'bold',
                                'white-space': 'nowrap',
                                'width': '100%',
                                'text-align': 'center',
                            });

                            cell.empty().append(span);
                        }

                        var cleaned_devices = special_devices.map(function (item) {
                            return item.device.replace(/\s+/g, '');
                        });

                        var devicetext = data.device.replace(/\s+/g, ''); // Clean the device text

                        if (cleaned_devices.includes(devicetext)) {
                            //console.log("device text: ", devicetext, ": ", cleaned_devices.includes(devicetext));
                            var cell = $('td', row).eq(2); // Adjust the cell index as needed

                            var span = $('<span>').text(devicetext).css({
                                'display': 'inline-block',
                                'padding': '5px 10px',
                                'border-radius': '20px',
                                'background-color': 'blue',
                                'color': 'white',
                                'font-weight': 'bold',
                                'white-space': 'nowrap',
                                'width': '100%',
                                'text-align': 'center',
                            }).addClass('blinking');
                            //}).addClass('blinking');

                            cell.empty().append(span);
                        }

                        // Iterate through each cell in the row
                        $('td', row).each(function (colIndex) {
                            var cellValue = $(this).text().trim();

                            if (cellValue === 'N/A') {
                                $(this).html('<i class="fa fa-minus" style="color:black; font-size: 200%"></i>');
                            }

                            if (cellValue === 'DONE-GREEN') {
                                $(this).html('<i class="fa-solid fa-circle" style="color:darkgreen; font-size: 200%"></i>');
                            }
                            if (cellValue === 'DONE-RED') {
                                $(this).html('<i class="fa-solid fa-circle" style="color:crimson; font-size: 200%"></i>');
                            }

                            if (cellValue === 'PENDING') {
                                $(this).html('<i class="fa-solid fa-circle-half-stroke" style="color:rgb(237, 120, 6); font-size: 200%"></i>');
                            }
                        });
                    }

                });


            },
            error: function (xhr, status, error) {
                console.error('Error fetching data:', error);
                Swal.fire({
                    icon: "error",
                    title: "Error Occured!",
                    text: error,
                });
                // Handle error scenario
            }
        });

        unload_spinner();

    }

    function edit_qty_form(lot_param) { // get pnashi details 
        $.ajax({
            url: 'index.aspx/edit_qty_func',
            type: 'POST',
            dataType: "JSON",
            data: JSON.stringify({ lotnumber: lot_param }),
            contentType: 'application/json; charset=utf-8',
            success: function (response) {
                get_all();
                // place data in the input box
                //mdl_editpinashilbl
                //console.log(response.d);




            },


            error: function (xhr, status, error) {
                console.error('Error fetching details:', error);
                // Handle error scenario
                Swal.fire({
                    icon: "error",
                    title: "Error Occured!",
                    text: error,
                });
            }
        });
        $('#txt_lotno_qty').val(lot_param);
        $('#mdl_edit_qty').modal('show');
    }

    $('#btn_close_qty').click(function () {
        $('#frm_edit_qty').find('input').each(function () {
            $(this).removeClass('is-valid');
            $(this).removeClass('is-invalid');
        });
    });

    function check_qty() {
        $('#frm_edit_qty').find('input').each(function () {
            if ($(this).val() === '') {
                $(this).removeClass('is-valid').addClass('is-invalid');
                // isValid = false;
            } else {
                $(this).removeClass('is-invalid').addClass('is-valid');
            }
        });
    }

    $('#btn_qty_lot').click(function () {
        //$('#txt_ong_updated_by').val(empno);//add currently logged user empno
        let isValid = true;
        check_qty();
        var msg = "";

        if ($('#txt_qty').val() === '') {
            isValid = false;
            msg = "NO DEKI";
            //console.log(msg);
            // $('#txt_ong_type').val('');
        }

        if (isValid) {
            Swal.fire({
                icon: "question",
                title: "Save changes?",
                showCancelButton: true,
                confirmButtonText: "Save",
            }).then((result) => {

                if (result.isConfirmed) {

                    update_qty_data();

                    get_all();


                    $('#frm_edit_os_ng').find('input').each(function () {
                        $(this).removeClass('is-valid');
                        $(this).removeClass('is-invalid');
                    });

                    $('#mdl_os_ng').modal('hide');



                }

            });

        } else {

            if (msg === 'NO DEKI') {

                Swal.fire({
                    icon: "info",
                    title: "Uh-oh..",
                    text: "Quantity not filled!",
                });

            }
        }


    });

/*    function update_qty_data() {

        var url;
        var data;
        var method;

        url = 'index.aspx/update_qty_data';

        data = JSON.stringify($("#frm_edit_qty").serializeJSON());
        method = 'POST';
        //console.log("getting form inputs from frm_edit_qty");
        //console.log(data);
        $.ajax({
            type: method,
            url: url,
            dataType: 'JSON',
            contentType: "application/json; charset=utf-8",
            data: data,
            success: function (response) {
                console.log("Di ka nakapasok sa conditon for Shipping");
                //console.log(response.d);
                if (response.d == 'SAVED TO DB') {
                    console.log("Nakapag save ka sa SHIPPING");
                    Swal.fire({
                        icon: "success",
                        title: "Successfully Saved!",
                        text: "Qty saved lot has been moved to Shipping.",

                    });
                } else {

                    Swal.fire({
                        icon: "error",
                        title: "Error Occured!",
                        text: response.d,
                    });

                }

                //console.log("successful insert from frm_editpinashi");
                $('#frm_edit_qty input[type="text"],input[type="number"]').val('');
                $('#mdl_edit_qty').modal('hide');

            }
        });
    }*/

    function update_qty_data() {
        var url = 'index.aspx/update_qty_data';
        var data = {
            txt_lotno_qty: $("#txt_lotno_qty").val(),
            txt_qty: $("#txt_qty").val()
        };
        var method = 'POST';

        $.ajax({
            type: method,
            url: url,
            dataType: 'json',
            contentType: "application/json; charset=utf-8",
            data: JSON.stringify(data),
            success: function (response) {
                console.log("Di ka nakapasok sa conditon for Shipping");
                if (response.d == 'SAVED TO DB') {
                    console.log("Nakapag save ka sa SHIPPING");
                    Swal.fire({
                        icon: "success",
                        title: "Successfully Saved!",
                        text: "Qty saved lot has been moved to Shipping.",
                    });
                } else {
                    Swal.fire({
                        icon: "error",
                        title: "Error Occured!",
                        text: response.d,
                    });
                }

                $('#frm_edit_qty input[type="text"],input[type="number"]').val('');
                $('#mdl_edit_qty').modal('hide');
            },
            error: function (error) {
                console.error("Error updating qty data: ", error);
            }
        });
    }



   

    var currentmodal1;

    function modal_displays(cm) {
        currentmodal1 = cm
        if (cm == "png" || cm == "osng") {




            $('#pnash_xray_user').addClass('').removeClass('visually-hidden');

            $('#pnash_sat_user').addClass('').removeClass('visually-hidden');

            $('#pnash_decap_user').addClass('').removeClass('visually-hidden');

            $('#txt_png_aucut').addClass('').removeClass('visually-hidden');
            $('#txt_png_shori').addClass('').removeClass('visually-hidden');
            $('#txt_png_wbnashi').addClass('').removeClass('visually-hidden');
            $('#txt_png_good').addClass('').removeClass('visually-hidden');
            $('#txt_png_defect').addClass('').removeClass('visually-hidden');

            $('#img1').addClass('').removeClass('visually-hidden');
            $('#img2').addClass('').removeClass('visually-hidden');
            $('#img3').addClass('').removeClass('visually-hidden');
            $('#img4').addClass('').removeClass('visually-hidden');
            $('#img5').addClass('').removeClass('visually-hidden');
            $('#img6').addClass('').removeClass('visually-hidden');

        }

        else if (cm == "ft_a1" || cm == "ft_a2" || cm == "ft_a3" || cm == "ft_a4" || cm == "ft_a5") {

            $('#pnash_xray_user').addClass('visually-hidden').removeClass('');


            $('#pnash_sat_user').addClass('').removeClass('visually-hidden');


            $('#pnash_decap_user').addClass('').removeClass('visually-hidden');


            $('#txt_png_aucut').addClass('').removeClass('visually-hidden');
            $('#txt_png_shori').addClass('').removeClass('visually-hidden');
            $('#txt_png_wbnashi').addClass('').removeClass('visually-hidden');
            $('#txt_png_good').addClass('').removeClass('visually-hidden');
            $('#txt_png_defect').addClass('').removeClass('visually-hidden');

            $('#img1').addClass('').removeClass('visually-hidden');
            $('#img2').addClass('visually-hidden').removeClass('');
            $('#img3').addClass('').removeClass('visually-hidden');
            $('#img4').addClass('').removeClass('visually-hidden');
            $('#img5').addClass('').removeClass('visually-hidden');
            $('#img6').addClass('').removeClass('visually-hidden');


        }

        else if (cm == "tp") {
            $('#pnash_xray_user').addClass('visually-hidden').removeClass('');

            $('#pnash_sat_user').addClass('').removeClass('visually-hidden');

            $('#pnash_decap_user').addClass('visually-hidden').removeClass('');


            $('#txt_png_aucut').addClass('').removeClass('visually-hidden');
            $('#txt_png_shori').addClass('').removeClass('visually-hidden');
            $('#txt_png_wbnashi').addClass('').removeClass('visually-hidden');
            $('#txt_png_good').addClass('').removeClass('visually-hidden');
            $('#txt_png_defect').addClass('').removeClass('visually-hidden');

            $('#img1').addClass('visually-hidden').removeClass('');
            $('#img2').addClass('visually-hidden').removeClass('');
            $('#img3').addClass('').removeClass('visually-hidden');
            $('#img4').addClass('visually-hidden').removeClass('');
            $('#img5').addClass('').removeClass('visually-hidden');
            $('#img6').addClass('').removeClass('visually-hidden');
        }

        else if (cm == "tp1" || cm == "tpm") {
            $('#pnash_xray_user').addClass('visually-hidden').removeClass('');

            $('#pnash_sat_user').addClass('visually-hidden').removeClass('');

            $('#pnash_decap_user').addClass('visually-hidden').removeClass('');

            $('#txt_png_aucut').addClass('').removeClass('visually-hidden');
            $('#txt_png_shori').addClass('').removeClass('visually-hidden');
            $('#txt_png_wbnashi').addClass('').removeClass('visually-hidden');
            $('#txt_png_good').addClass('').removeClass('visually-hidden');
            $('#txt_png_defect').addClass('').removeClass('visually-hidden');

            $('#img1').addClass('').removeClass('visually-hidden');
            $('#img2').addClass('visually-hidden').removeClass('');
            $('#img3').addClass('visually-hidden').removeClass('');
            $('#img4').addClass('visually-hidden').removeClass('');
            $('#img5').addClass('').removeClass('visually-hidden');
            $('#img6').addClass('').removeClass('visually-hidden');
        }



    }

    function get_pnashi_data(lot_param, keepsample_param) { // get pnashi details 

        if (!fname && !lname) {
            Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!",

            });
        }
        else {

            $.ajax({
                url: 'index.aspx/get_pnashi_data',
                type: 'POST',
                dataType: "JSON",
                data: JSON.stringify({ lotnumber: lot_param, keepsample: keepsample_param }),
                contentType: 'application/json; charset=utf-8',
                success: function (data) {
                    get_all();

                    current_modal = "png";
                    $('#txt_png_save').val(current_modal);
                    modal_displays($('#txt_png_save').val());

                    $('#mdl_editpinashilbl').text("Edit PNASHI NG");

                    $('#txt_png_actqty').val(data.d[0].png_actqty);

                    $('#txt_png_analysis_by').val(data.d[0].png_analysis_by);

                    $('#txt_png_decap_pn').val(data.d[0].png_decap_pn);
                    $('#txt_png_decap_n').val(data.d[0].png_decap_n);

                    $('#txt_png_sat_pn').val(data.d[0].png_sat_pn);
                    $('#txt_png_sat_n').val(data.d[0].png_sat_n);

                    $('#txt_png_v_pn').val(data.d[0].png_v_pn);
                    $('#txt_png_v_n').val(data.d[0].png_v_n);

                    $('#txt_png_xray_pn').val(data.d[0].png_xray_pn);
                    $('#txt_png_xray_n').val(data.d[0].png_xray_n);

                    $('#txt_png_lotnumber').val(data.d[0].lotnumber);

                    $('#txt_png_analysisby').val(empno);

                    $('#txt_png_updated_by').val(empno);

                    $('#txt_png_xray_inspector').val(data.d[0].png_xray_insp);
                    $('#txt_png_sat_inspector').val(data.d[0].png_sat_insp);
                    $('#txt_png_decap_inspector').val(data.d[0].png_decap_insp);
                    $('#txt_png_aucut').val(data.d[0].png_aucut);
                    $('#txt_png_shori').val(data.d[0].png_shori);
                    $('#txt_png_wbnashi').val(data.d[0].png_wbnashi);
                    $('#txt_png_pnashi').val(data.d[0].png_pnashi);
                    $('#txt_png_good').val(data.d[0].png_good);
                    $('#txt_png_defect').val(data.d[0].png_defect);

                    current_lotno = data.d[0].lotnumber;

                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "1");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "2");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "3");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "4");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "5");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "6");

                },


                error: function (xhr, status, error) {
                    console.error('Error fetching details:', error);
               
                    // Handle error scenario
                    Swal.fire({
                        icon: "error",
                        title: "Error Occured!",
                        text: error,
                    });
                }
            });

            $('#mdl_visual_deki').modal('show');

        }



    }

    function get_ong_data(lot_param, keepsample_param) { // get pnashi details

        if (!fname && !lname) {
            Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!",

            });
        }
        else {

            $.ajax({
                url: 'index.aspx/get_ong_data',
                type: 'POST',
                dataType: "JSON",
                data: JSON.stringify({ lotnumber: lot_param, keepsample: keepsample_param }),
                contentType: 'application/json; charset=utf-8',
                success: function (data) {
                    get_all();
                    // place data in the input box
                    //mdl_editpinashilbl
                    //console.log(data);

                    current_modal = "osng";
                    $('#txt_png_save').val(current_modal);
                    modal_displays($('#txt_png_save').val());


                    $('#mdl_editpinashilbl').text("Edit OS NG");

                    $('#txt_png_actqty').val(data.d[0].ong_actqty);

                    $('#txt_png_analysis_by').val(data.d[0].ong_analysis_by);

                    $('#txt_png_decap_pn').val(data.d[0].ong_decap_pn);
                    $('#txt_png_decap_n').val(data.d[0].ong_decap_n);

                    $('#txt_png_sat_pn').val(data.d[0].ong_sat_pn);
                    $('#txt_png_sat_n').val(data.d[0].ong_sat_n);

                    $('#txt_png_v_pn').val(data.d[0].ong_v_pn);
                    $('#txt_png_v_n').val(data.d[0].ong_v_n);

                    $('#txt_png_xray_pn').val(data.d[0].ong_xray_pn);
                    $('#txt_png_xray_n').val(data.d[0].ong_xray_n);

                    $('#txt_png_lotnumber').val(data.d[0].lotnumber);

                    $('#txt_png_analysisby').val(empno);

                    $('#txt_png_updated_by').val(empno);

                    current_lotno = data.d[0].lotnumber;

                    $('#txt_png_xray_inspector').val(data.d[0].ong_xray_insp);
                    $('#txt_png_sat_inspector').val(data.d[0].ong_sat_insp);
                    $('#txt_png_decap_inspector').val(data.d[0].ong_decap_insp);
                    $('#txt_png_aucut').val(data.d[0].ong_aucut);
                    $('#txt_png_shori').val(data.d[0].ong_shori);
                    $('#txt_png_wbnashi').val(data.d[0].ong_wbnashi);
                    $('#txt_png_pnashi').val(data.d[0].ong_pnashi);
                    $('#txt_png_good').val(data.d[0].ong_good);
                    $('#txt_png_defect').val(data.d[0].ong_defect);

                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "1");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "2");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "3");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "4");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "5");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "6");

                },


                error: function (xhr, status, error) {
                    console.error('Error fetching details:', error);
                
                    // Handle error scenario
                    Swal.fire({
                        icon: "error",
                        title: "Error Occured!",
                        text: error,
                    });
                }
            });

            $('#mdl_visual_deki').modal('show');
        }



    }

    function get_ft_a1_data(lot_param, keepsample_param) { // get pnashi details
        if (!fname && !lname) {
            Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!",

            });
        }
        else {

            $.ajax({
                url: 'index.aspx/get_ft_a1_data',
                type: 'POST',
                dataType: "JSON",
                data: JSON.stringify({ lotnumber: lot_param, keepsample: keepsample_param }),
                contentType: 'application/json; charset=utf-8',
                success: function (data) {
                    get_all();
                    $('#mdl_editpinashilbl').text("Edit FT A1 NG");
                    current_modal = "ft_a1";
                    $('#txt_png_save').val(current_modal);
                    modal_displays($('#txt_png_save').val());
                    $('#txt_png_actqty').val(data.d[0].ft_a1_actqty);

                    $('#txt_png_analysis_by').val(data.d[0].ft_a1_analysis_by);

                    $('#txt_png_decap_pn').val(data.d[0].ft_a1_decap_pn);
                    $('#txt_png_decap_n').val(data.d[0].ft_a1_decap_n);

                    $('#txt_png_sat_pn').val(data.d[0].ft_a1_sat_pn);
                    $('#txt_png_sat_n').val(data.d[0].ft_a1_sat_n);

                    $('#txt_png_v_pn').val(data.d[0].ft_a1_v_pn);
                    $('#txt_png_v_n').val(data.d[0].ft_a1_v_n);


                    $('#txt_png_lotnumber').val(data.d[0].lotnumber);

                    $('#txt_png_analysisby').val(empno);

                    $('#txt_png_updated_by').val(empno);

                    current_lotno = data.d[0].lotnumber;
                    $('#txt_png_xray_inspector').val(data.d[0].ft_a1_xray_insp);
                    $('#txt_png_sat_inspector').val(data.d[0].ft_a1_sat_insp);
                    $('#txt_png_decap_inspector').val(data.d[0].ft_a1_decap_insp);
                    $('#txt_png_aucut').val(data.d[0].ft_a1_aucut);
                    $('#txt_png_shori').val(data.d[0].ft_a1_shori);
                    $('#txt_png_wbnashi').val(data.d[0].ft_a1_wbnashi);
                    $('#txt_png_pnashi').val(data.d[0].ft_a1_pnashi);
                    $('#txt_png_good').val(data.d[0].ft_a1_good);
                    $('#txt_png_defect').val(data.d[0].ft_a1_defect);

                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "1");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "2");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "3");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "4");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "5");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "6");

                },

                error: function (xhr, status, error) {
                    console.error('Error fetching details:', error);
                    // Handle error scenario
                    Swal.fire({
                        icon: "error",
                        title: "Error Occured!",
                        text: error,
                    });
                }
            });

            $('#mdl_visual_deki').modal('show');
        }
    }

    function get_ft_a2_data(lot_param, keepsample_param) { // get pnashi details

        if (!fname && !lname) {
            Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!",

            });
        }
        else {
            $.ajax({
                url: 'index.aspx/get_ft_a2_data',
                type: 'POST',
                dataType: "JSON",
                data: JSON.stringify({ lotnumber: lot_param, keepsample: keepsample_param }),
                contentType: 'application/json; charset=utf-8',
                success: function (data) {
                    get_all();
                    $('#mdl_editpinashilbl').text("Edit FT A2 NG");
                    current_modal = "ft_a2";
                    $('#txt_png_save').val(current_modal);
                    modal_displays($('#txt_png_save').val());
                    $('#txt_png_actqty').val(data.d[0].ft_a2_actqty);
                    $('#txt_png_analysis_by').val(data.d[0].ft_a2_analysis_by);
                    $('#txt_png_decap_pn').val(data.d[0].ft_a2_decap_pn);
                    $('#txt_png_decap_n').val(data.d[0].ft_a2_decap_n);
                    $('#txt_png_sat_pn').val(data.d[0].ft_a2_sat_pn);
                    $('#txt_png_sat_n').val(data.d[0].ft_a2_sat_n);
                    $('#txt_png_v_pn').val(data.d[0].ft_a2_v_pn);
                    $('#txt_png_v_n').val(data.d[0].ft_a2_v_n);
                    $('#txt_png_lotnumber').val(data.d[0].lotnumber);
                    $('#txt_png_analysisby').val(empno);
                    $('#txt_png_updated_by').val(empno);

                    current_lotno = data.d[0].lotnumber;

                    $('#txt_png_xray_inspector').val(data.d[0].ft_a2_xray_insp);
                    $('#txt_png_sat_inspector').val(data.d[0].ft_a2_sat_insp);
                    $('#txt_png_decap_inspector').val(data.d[0].ft_a2_decap_insp);
                    $('#txt_png_aucut').val(data.d[0].ft_a2_aucut);
                    $('#txt_png_shori').val(data.d[0].ft_a2_shori);
                    $('#txt_png_wbnashi').val(data.d[0].ft_a2_wbnashi);
                    $('#txt_png_pnashi').val(data.d[0].ft_a2_pnashi);
                    $('#txt_png_good').val(data.d[0].ft_a2_good);
                    $('#txt_png_defect').val(data.d[0].ft_a2_defect);

                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "1");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "2");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "3");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "4");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "5");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "6");


                },


                error: function (xhr, status, error) {
                    console.error('Error fetching details:', error);
                    // Handle error scenario
                    Swal.fire({
                        icon: "error",
                        title: "Error Occured!",
                        text: error,
                    });
                }
            });
            $('#mdl_visual_deki').modal('show');
        }

    }

    function get_ft_a3_data(lot_param, keepsample_param) { // get pnashi details
        if (!fname && !lname) {
            Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!",

            });
        }
        else {
            $.ajax({
                url: 'index.aspx/get_ft_a3_data',
                type: 'POST',
                dataType: "JSON",
                data: JSON.stringify({ lotnumber: lot_param, keepsample: keepsample_param }),
                contentType: 'application/json; charset=utf-8',
                success: function (data) {
                    get_all();
                    $('#mdl_editpinashilbl').text("Edit FT A3 NG");
                    current_modal = "ft_a3";
                    $('#txt_png_save').val(current_modal);
                    modal_displays($('#txt_png_save').val());
                    $('#txt_png_actqty').val(data.d[0].ft_a3_actqty);
                    $('#txt_png_analysis_by').val(data.d[0].ft_a3_analysis_by);
                    $('#txt_png_decap_pn').val(data.d[0].ft_a3_decap_pn);
                    $('#txt_png_decap_n').val(data.d[0].ft_a3_decap_n);
                    $('#txt_png_sat_pn').val(data.d[0].ft_a3_sat_pn);
                    $('#txt_png_sat_n').val(data.d[0].ft_a3_sat_n);
                    $('#txt_png_v_pn').val(data.d[0].ft_a3_v_pn);
                    $('#txt_png_v_n').val(data.d[0].ft_a3_v_n);
                    $('#txt_png_lotnumber').val(data.d[0].lotnumber);
                    $('#txt_png_analysisby').val(empno);
                    $('#txt_png_updated_by').val(empno);

                    current_lotno = data.d[0].lotnumber;

                    $('#txt_png_xray_inspector').val(data.d[0].ft_a3_xray_insp);
                    $('#txt_png_sat_inspector').val(data.d[0].ft_a3_sat_insp);
                    $('#txt_png_decap_inspector').val(data.d[0].ft_a3_decap_insp);
                    $('#txt_png_aucut').val(data.d[0].ft_a3_aucut);
                    $('#txt_png_shori').val(data.d[0].ft_a3_shori);
                    $('#txt_png_wbnashi').val(data.d[0].ft_a3_wbnashi);
                    $('#txt_png_pnashi').val(data.d[0].ft_a3_pnashi);
                    $('#txt_png_good').val(data.d[0].ft_a3_good);
                    $('#txt_png_defect').val(data.d[0].ft_a3_defect);

                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "1");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "2");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "3");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "4");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "5");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "6");

                },


                error: function (xhr, status, error) {
                    console.error('Error fetching details:', error);
                    // Handle error scenario
                    Swal.fire({
                        icon: "error",
                        title: "Error Occured!",
                        text: error,
                    });
                }
            });
            $('#mdl_visual_deki').modal('show');
        }
    }

    function get_ft_a4_data(lot_param, keepsample_param) { // get pnashi details 
        if (!fname && !lname) {
            Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!",

            });
        }
        else {
            $.ajax({
                url: 'index.aspx/get_ft_a4_data',
                type: 'POST',
                dataType: "JSON",
                data: JSON.stringify({ lotnumber: lot_param, keepsample: keepsample_param }),
                contentType: 'application/json; charset=utf-8',
                success: function (data) {
                    get_all();
                    current_modal = "ft_a4";
                    $('#mdl_editpinashilbl').text("Edit FT A4 NG");
                    $('#txt_png_save').val(current_modal);
                    modal_displays($('#txt_png_save').val());
                    $('#txt_png_actqty').val(data.d[0].ft_a4_actqty);
                    $('#txt_png_analysis_by').val(data.d[0].ft_a4_analysis_by);
                    $('#txt_png_decap_pn').val(data.d[0].ft_a4_decap_pn);
                    $('#txt_png_decap_n').val(data.d[0].ft_a4_decap_n);
                    $('#txt_png_sat_pn').val(data.d[0].ft_a4_sat_pn);
                    $('#txt_png_sat_n').val(data.d[0].ft_a4_sat_n);
                    $('#txt_png_v_pn').val(data.d[0].ft_a4_v_pn);
                    $('#txt_png_v_n').val(data.d[0].ft_a4_v_n);
                    $('#txt_png_lotnumber').val(data.d[0].lotnumber);
                    $('#txt_png_analysisby').val(empno);
                    $('#txt_png_updated_by').val(empno);

                    current_lotno = data.d[0].lotnumber;

                    $('#txt_png_xray_inspector').val(data.d[0].ft_a4_xray_insp);
                    $('#txt_png_sat_inspector').val(data.d[0].ft_a4_sat_insp);
                    $('#txt_png_decap_inspector').val(data.d[0].ft_a4_decap_insp);
                    $('#txt_png_aucut').val(data.d[0].ft_a4_aucut);
                    $('#txt_png_shori').val(data.d[0].ft_a4_shori);
                    $('#txt_png_wbnashi').val(data.d[0].ft_a4_wbnashi);
                    $('#txt_png_pnashi').val(data.d[0].ft_a4_pnashi);
                    $('#txt_png_good').val(data.d[0].ft_a4_good);
                    $('#txt_png_defect').val(data.d[0].ft_a4_defect);

                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "1");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "2");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "3");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "4");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "5");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "6");
                },


                error: function (xhr, status, error) {
                    console.error('Error fetching details:', error);
                    // Handle error scenario
                    Swal.fire({
                        icon: "error",
                        title: "Error Occured!",
                        text: error,
                    });
                }
            });
            $('#mdl_visual_deki').modal('show');

        }


    }

    function get_ft_a5_data(lot_param, keepsample_param) { // get pnashi details
        if (!fname && !lname) {
            Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!",

            });
        }
        else {
            $.ajax({
                url: 'index.aspx/get_ft_a5_data',
                type: 'POST',
                dataType: "JSON",
                data: JSON.stringify({ lotnumber: lot_param, keepsample: keepsample_param }),
                contentType: 'application/json; charset=utf-8',
                success: function (data) {
                    get_all();
                    current_modal = "ft_a5";
                    $('#mdl_editpinashilbl').text("Edit FT A5 NG");
                    $('#txt_png_save').val(current_modal);
                    modal_displays($('#txt_png_save').val());
                    $('#txt_png_actqty').val(data.d[0].ft_a5_actqty);
                    $('#txt_png_analysis_by').val(data.d[0].ft_a5_analysis_by);
                    $('#txt_png_decap_pn').val(data.d[0].ft_a5_decap_pn);
                    $('#txt_png_decap_n').val(data.d[0].ft_a5_decap_n);
                    $('#txt_png_sat_pn').val(data.d[0].ft_a5_sat_pn);
                    $('#txt_png_sat_n').val(data.d[0].ft_a5_sat_n);
                    $('#txt_png_v_pn').val(data.d[0].ft_a5_v_pn);
                    $('#txt_png_v_n').val(data.d[0].ft_a5_v_n);
                    $('#txt_png_lotnumber').val(data.d[0].lotnumber);
                    $('#txt_png_analysisby').val(empno);
                    $('#txt_png_updated_by').val(empno);

                    current_lotno = data.d[0].lotnumber;

                    $('#txt_png_xray_inspector').val(data.d[0].ft_a5_xray_insp);
                    $('#txt_png_sat_inspector').val(data.d[0].ft_a5_sat_insp);
                    $('#txt_png_decap_inspector').val(data.d[0].ft_a5_decap_insp);
                    $('#txt_png_aucut').val(data.d[0].ft_a5_aucut);
                    $('#txt_png_shori').val(data.d[0].ft_a5_shori);
                    $('#txt_png_wbnashi').val(data.d[0].ft_a5_wbnashi);
                    $('#txt_png_pnashi').val(data.d[0].ft_a5_pnashi);
                    $('#txt_png_good').val(data.d[0].ft_a5_good);
                    $('#txt_png_defect').val(data.d[0].ft_a5_defect);

                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "1");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "2");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "3");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "4");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "5");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "6");
                },


                error: function (xhr, status, error) {
                    console.error('Error fetching details:', error);
                    // Handle error scenario
                    Swal.fire({
                        icon: "error",
                        title: "Error Occured!",
                        text: error,
                    });
                }
            });
            $('#mdl_visual_deki').modal('show');
        }


    }

    function get_tp_data(lot_param, keepsample_param) { // get pnashi details 
        if (!fname && !lname) {
            Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!",

            });
        }
        else {
            $.ajax({
                url: 'index.aspx/get_tp_data',
                type: 'POST',
                dataType: "JSON",
                data: JSON.stringify({ lotnumber: lot_param, keepsample: keepsample_param }),
                contentType: 'application/json; charset=utf-8',
                success: function (data) {
                    get_all();

                    current_modal = "tp";
                    $('#mdl_editpinashilbl').text("Edit TP NG");
                    $('#txt_png_save').val(current_modal);
                    modal_displays($('#txt_png_save').val());
                    $('#txt_png_actqty').val(data.d[0].tp_actqty);
                    $('#txt_png_analysis_by').val(data.d[0].tp_analysis_by);
                    $('#txt_png_sat_pn').val(data.d[0].tp_sat_pn);
                    $('#txt_png_sat_n').val(data.d[0].tp_sat_n);
                    $('#txt_png_v_pn').val(data.d[0].tp_v_pn);
                    $('#txt_png_v_n').val(data.d[0].tp_v_n);
                    $('#txt_png_lotnumber').val(data.d[0].lotnumber);
                    $('#txt_png_analysisby').val(empno);
                    $('#txt_png_updated_by').val(empno);

                    current_lotno = data.d[0].lotnumber;

                    $('#txt_png_xray_inspector').val(data.d[0].tp_xray_insp);
                    $('#txt_png_sat_inspector').val(data.d[0].tp_sat_insp);
                    $('#txt_png_decap_inspector').val(data.d[0].tp_decap_insp);
                    $('#txt_png_aucut').val(data.d[0].tp_aucut);
                    $('#txt_png_shori').val(data.d[0].tp_shori);
                    $('#txt_png_wbnashi').val(data.d[0].tp_wbnashi);
                    $('#txt_png_pnashi').val(data.d[0].tp_pnashi);
                    $('#txt_png_good').val(data.d[0].tp_good);
                    $('#txt_png_defect').val(data.d[0].tp_defect);

                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "1");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "2");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "3");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "4");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "5");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "6");
                },

                error: function (xhr, status, error) {
                    console.error('Error fetching details:', error);
                    // Handle error scenario
                    Swal.fire({
                        icon: "error",
                        title: "Error Occured!",
                        text: error,
                    });
                }
            });
            $('#mdl_visual_deki').modal('show');

        }

    }

    function get_tp1_data(lot_param, keepsample_param) { // get pnashi details 
        if (!fname && !lname) {
            Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!",

            });
        }
        else {
            $.ajax({
                url: 'index.aspx/get_tp1_data',
                type: 'POST',
                dataType: "JSON",
                data: JSON.stringify({ lotnumber: lot_param, keepsample: keepsample_param }),
                contentType: 'application/json; charset=utf-8',
                success: function (data) {
                    get_all();
                    current_modal = "tp1";
                    $('#txt_png_save').val(current_modal);
                    modal_displays($('#txt_png_save').val());
                    $('#mdl_editpinashilbl').text("Edit TP NG");
                    $('#txt_tp1_actqty').val(data.d[0].tp_actqty1);
                    $('#txt_tp1_analysis_by').val(data.d[0].tp_analysis_by1);
                    $('#txt_tp1_v_pn').val(data.d[0].tp_v_pn1);
                    $('#txt_tp1_v_n').val(data.d[0].tp_v_n1);
                    $('#txt_tp1_lotnumber').val(data.d[0].lotnumber);
                    $('#txt_tp1_analysisby').val(empno);
                    $('#txt_tp1_updated_by').val(empno);

                    current_lotno = data.d[0].lotnumber;

                    $('#txt_png_xray_inspector').val(data.d[0].tp_xray_insp1);
                    $('#txt_png_sat_inspector').val(data.d[0].tp_sat_insp1);
                    $('#txt_png_decap_inspector').val(data.d[0].tp_decap_insp1);
                    $('#txt_png_aucut').val(data.d[0].tp_aucut1);
                    $('#txt_png_shori').val(data.d[0].tp_shori1);
                    $('#txt_png_wbnashi').val(data.d[0].tp_wbnashi1);
                    $('#txt_png_pnashi').val(data.d[0].tp_pnashi1);
                    $('#txt_png_good').val(data.d[0].tp_good1);
                    $('#txt_png_defect').val(data.d[0].tp_defect1);

                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "1");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "2");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "3");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "4");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "5");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "6");
                },


                error: function (xhr, status, error) {
                    console.error('Error fetching details:', error);
                    // Handle error scenario
                    Swal.fire({
                        icon: "error",
                        title: "Error Occured!",
                        text: error,
                    });
                }
            });
            $('#mdl_visual_deki').modal('show');

        }

    }

    function get_tpm_data(lot_param, keepsample_param) { // get pnashi details 
        if (!fname && !lname) {
            Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!",

            });
        }
        else {
            $.ajax({
                url: 'index.aspx/get_tpm_data',
                type: 'POST',
                dataType: "JSON",
                data: JSON.stringify({ lotnumber: lot_param, keepsample: keepsample_param }),
                contentType: 'application/json; charset=utf-8',
                success: function (data) {
                    get_all();
                    current_modal = "tpm";
                    $('#txt_png_save').val(current_modal);
                    $('#mdl_editpinashilbl').text("Edit TP MECHA NG");
                    modal_displays($('#txt_png_save').val());
                    $('#txt_tpm_actqty').val(data.d[0].tpm_actqty);
                    $('#txt_tpm_analysis_by').val(data.d[0].tpm_analysis_by);
                    $('#txt_tpm_v_pn').val(data.d[0].tpm_v_pn);
                    $('#txt_tpm_v_n').val(data.d[0].tpm_v_n);
                    $('#txt_tpm_lotnumber').val(data.d[0].lotnumber);
                    $('#txt_tpm_analysisby').val(empno);
                    $('#txt_tpm_updated_by').val(empno);

                    current_lotno = data.d[0].lotnumber;

                    $('#txt_png_xray_inspector').val(data.d[0].tpm_xray_insp);
                    $('#txt_png_sat_inspector').val(data.d[0].tpm_sat_insp);
                    $('#txt_png_decap_inspector').val(data.d[0].tpm_decap_insp);
                    $('#txt_png_aucut').val(data.d[0].tpm_aucut);
                    $('#txt_png_shori').val(data.d[0].tpm_shori);
                    $('#txt_png_wbnashi').val(data.d[0].tpm_wbnashi);
                    $('#txt_png_pnashi').val(data.d[0].tpm_pnashi);
                    $('#txt_png_good').val(data.d[0].tpm_good);
                    $('#txt_png_defect').val(data.d[0].tpm_defect);

                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "1");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "2");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "3");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "4");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "5");
                    checkImageExists(baseurl + "/MRACS/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "6");
                },


                error: function (xhr, status, error) {
                    console.error('Error fetching details:', error);
                    // Handle error scenario
                    Swal.fire({
                        icon: "error",
                        title: "Error Occured!",
                        text: error,
                    });
                }
            });
            $('#mdl_visual_deki').modal('show');
        }

    }

    function checkImageExists(basePath, imgno) {
        console.log("STARTING TO RETRIVE IMAGE");
        var imageFound = false;

        var imagePath = basePath + imgno + ".png";

        $.ajax({
            url: imagePath,
            type: 'HEAD',
            success: function () {
                // If the image exists, set it to the img tag
                $("#png_imgUpload_" + imgno).removeAttr("src");

                //console.log("found img");
                // Append a unique query string to prevent caching
                var newImagePath = imagePath + "?t=" + new Date().getTime();
                $("#png_imgUpload_" + imgno).attr("src", newImagePath);


                imageFound = true;
            },
            error: function () {
                // Check the next extension
                if (!imageFound) {
                    //console.log("not found img");
                    $("#png_imgUpload_" + imgno).attr("src", "default.png");
                }
            }
        });

        return;
    }

    $('#btn_close_pinashi').click(function () {
        $('#frm_editpinashi').find('input').each(function () {
            $(this).removeClass('is-valid');
            $(this).removeClass('is-invalid');
        });
    });

    $('#btn_close_addlot').click(function () {
        $('#frm_addlot').find('input').each(function () {
            $(this).removeClass('is-valid');
            $(this).removeClass('is-invalid');
        });
    });

    function check_pnashi() {
        $('#frm_editpinashi').find('input').each(function () {
            if ($(this).val() === '') {
                $(this).removeClass('is-valid').addClass('is-invalid');
                // isValid = false;
            } else {
                $(this).removeClass('is-invalid').addClass('is-valid');
            }
        });
    }

    $('#btn_pinashi').click(function () {
        $('#txt_pnashi_updated_by').val(empno);//add currently logged user empno
        let isValid = true;
        var msg = "";

        var input1 = $('#txt_png_actqty').val();
        var input2 = $('#txt_png_v_pn').val();
        var input3 = $('#txt_png_v_n').val();
        var input4 = $('#txt_png_xray_pn').val();
        var input5 = $('#txt_png_xray_n').val();
        var input6 = $('#txt_png_sat_pn').val();
        var input7 = $('#txt_png_sat_n').val();
        var input8 = $('#txt_png_decap_pn').val();
        var input9 = $('#txt_png_decap_n').val();



        var inputs1to3 = [input1, input2, input3];





        if (current_modal == "png" || current_modal == "osng") {

            var inputs4to9 = [input4, input5, input6, input7, input8, input9];
        }

        else if (current_modal == "ft_a1" || current_modal == "ft_a2" || current_modal == "ft_a3" || current_modal == "ft_a4" || current_modal == "ft_a5") {
            var inputs4to9 = [input6, input7, input8, input9];

        }

        else if (current_modal == "tp") {
            var inputs4to9 = [input6, input7];
        }

        else if (current_modal == "tp1" || current_modal == "tpm") {
            var inputs4to9 = [null];
        }


        var isanyinput1to3isempty = inputs1to3.some(function (val) {
            return val === null || val === '';
        });

        var areallinput4to9isempty = inputs4to9.every(function (val) {
            return val === null || val === '';
        });

        var isanyinput4to9isempty = inputs4to9.some(function (val) {
            return val === null || val === '';
        });


        check_pnashi();


        if (isanyinput1to3isempty) {

            isValid = false;
            msg = "NO DEKI";
            console.log(msg);
            $('#txt_png_type').val('');

        } else if (!isanyinput1to3isempty && areallinput4to9isempty) {

            isValid = true;
            msg = "DEKI";
            console.log(msg);
            $('#txt_png_type').val(msg);

        } else if (!isanyinput1to3isempty && isanyinput4to9isempty) {

            isValid = false;
            msg = "NO XSD";
            console.log(msg);
            $('#txt_png_type').val('');

        } else if (!isanyinput1to3isempty && !isanyinput4to9isempty) {

            isValid = true;
            msg = "XSD";
            console.log(msg);
            $('#txt_png_type').val(msg);

        }



        if (isValid) {

            Swal.fire({
                icon: "question",
                title: "Save changes?",
                showCancelButton: true,
                confirmButtonText: "Save",
            }).then((result) => {

                if (result.isConfirmed) {

                    update_pnashi_data();

                    get_all();

                    //Swal.fire("PNASHI NG Saved!", "", "success")

                    $('#frm_editpinashi').find('input').each(function () {
                        $(this).removeClass('is-valid');
                        $(this).removeClass('is-invalid');
                    });

                    $('#mdl_visual_deki').modal('hide');
                }

            });

        } else {

            //alert('Please fill out all fields');
            if (msg === 'NO DEKI') {

                Swal.fire({
                    icon: "info",
                    title: "Uh-oh..",
                    text: "DEKI must fill up first!",
                });

            } else if (msg === 'NO XSD') {
                Swal.fire({
                    icon: "info",
                    title: "Uh-oh..",
                    text: "COMPLETE filling up first (XRAY, SAT and DECAP)!",
                });
            }

        }


    });
    function update_pnashi_data() {
        var url = 'index.aspx/update_pnashi_data';
        var data = JSON.stringify($("#frm_editpinashi").serializeJSON());
        var method = 'POST';

        $.ajax({
            type: method,
            url: url,
            dataType: 'JSON',
            contentType: "application/json; charset=utf-8",
            data: data,
            success: function (response) {
                console.log("the data is " + response.d);
                console.log("the data is " + data);
                if (response.d == 'VISUAL') {
                    Swal.fire({
                        icon: "success",
                        title: "Successfully saved!",
                        text: "DEKI VISUAL Inspection Saved.",
                    });
                } else if (response.d == 'XRAY') {
                    Swal.fire({
                        icon: "success",
                        title: "Successfully saved!",
                        text: "PNASHI NG XRAY Saved.",
                    });
                } else if (response.d == 'SAT') {
                    Swal.fire({
                        icon: "success",
                        title: "Successfully Saved!",
                        text: "PNASHI NG SAT Saved.",
                    });
                } else if (response.d == 'DECAP') {
                    Swal.fire({
                        icon: "success",
                        title: "Successfully Saved!",
                        text: "PNASHI NG DECAP Saved.",
                    });
                } else if (response.d == 'INVALID') {
                    Swal.fire({
                        icon: "info",
                        title: "Failed to save!",
                        text: "Unable to save due to unfinished fillup.",
                    });
                } else if (response.d == 'SAVED TO DB') {
                    saveToDB();
                    //checkLotNumberAndSave()
                    
                } else {
                    console.log("Maleeeeeeeeee");
                    Swal.fire({
                        icon: "error",
                        title: "Error Occurred!",
                        text: response.d,
                    });
                }

                $('#frm_editpinashi input[type="text"],input[type="number"]').val('');
                $('#mdl_addlotlbl').modal('hide');
            }
        });
    }

    function checkLotNumberAndSave() {
        var lotNumber = $("#txt_png_lotnumber").val();
        console.log("Lot Number: ", lotNumber);

        $.ajax({
            type: 'POST',
            url: 'index.aspx/check_lotnumber',
            dataType: 'json',
            contentType: "application/json; charset=utf-8",
            data: JSON.stringify({ lotnumber: lotNumber }),
            success: function (response) {
                console.log("test");
                console.log(response);
                if (response.d.existsInView) {
                    console.log(response);
                    if (response.d.lotStatus === 'DONE') {
                        console.log("Proceeding with update_qty_data");
                        update_qty_data();
                    }
                }
            },
            error: function (error) {
                console.error("Error checking lot number: ", error);
            }
        });
    }

    function saveToDB() {
       // checkLotNumberAndSave();
        Swal.fire({
            icon: "success",
            title: "Successfully Saved!",
            text: "QAT data saved.",
        });
    }


  /*  function update_pnashi_data() {

        var url;
        var data;
        var method;

        url = 'index.aspx/update_pnashi_data';

        data = JSON.stringify($("#frm_editpinashi").serializeJSON());
        method = 'POST';
        //console.log("getting form inputs from frm_editpinashi");
        //console.log(data);
        $.ajax({
            type: method,
            url: url,
            dataType: 'JSON',
            contentType: "application/json; charset=utf-8",
            data: data,
            success: function (response) {
                //console.log(response.d);
                if (response.d == 'VISUAL') {

                    Swal.fire({
                        icon: "success",
                        title: "Successfully saved!",
                        text: "DEKI VISUAL Inspection Saved.",

                    });

                } else if (response.d == 'XRAY') {

                    Swal.fire({
                        icon: "success",
                        title: "Successfully saved!",
                        text: "PNASHI NG XRAY Saved.",

                    });

                } else if (response.d == 'SAT') {

                    Swal.fire({
                        icon: "success",
                        title: "Successfully Saved!",
                        text: "PNASHI NG SAT Saved.",

                    });

                } else if (response.d == 'DECAP') {

                    Swal.fire({
                        icon: "success",
                        title: "Successfully Saved!",
                        text: "PNASHI NG DECAP Saved.",

                    });

                } else if (response.d == 'INVALID') {

                    Swal.fire({
                        icon: "info",
                        title: "Failed to save!",
                        text: "Unable to save due to unfinised fillup.",

                    });

                } else if (response.d == 'SAVED TO DB') {
                    console.log("Nakapag save ka sa QAT");
                    Swal.fire({
                        icon: "success",
                        title: "Successfully Saved!",
                        text: "QAT data saved.",

                    });
                }
                else {

                    Swal.fire({
                        icon: "error",
                        title: "Error Occured!",
                        text: response.d,
                    });

                }

                console.log("successful insert from frm_editpinashi");
                $('#frm_editpinashi input[type="text"],input[type="number"]').val('');
                $('#mdl_addlotlbl').modal('hide');

            }
        });
    }*/

    $(document).on('click', '#open_mdl_deki', function () {

        if (!fname && !lname) {
            Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!",

            });
        }
        else {
            $('#mdl_deki').modal('show');
        }

    });

    $(document).on('click', '#btn_addlot_update', function () {



        if (!fname && !lname) {
            Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!",

            });
        } else {



            populateselects();

            clearValidationClasses();

            $('.form-check-input').each(function () {
                setHiddenInput($(this));
            });

            var option1 = $('#fb1').is(':checked');
            var option2 = $('#fb2').is(':checked');

            var isValid = true;

            if (option1) {

                var elementIds = [
                    '#txt_lotslipqr',
                    '#txt_pkg',
                    '#txt_device',
                    '#txt_deki_inspector',
                    '#txt_lotno',
                    '#keepsample-select',
                    '#txt_deki_ks_qty',
                    '#txt_deki_pn',
                    '#txt_deki_n',
                    //'#txt_deki_remarks',
                    //'#process-select',
                    '#location-select'
                    //'#defect-select',
                    //'#txt_deki_defect_details',
                    //'#feedback-select',
                    //'#rankmode-select',
                    //'#feedbackprocess-select',
                    //'#floor-select',
                    //'#txt_deki_cavity',
                    //'#issued-select',
                    //'#txt_deki_tr'
                ];

                elementIds.forEach(function (id) {
                    var element = $(id);
                    if (element.length && !validateElement(element)) {
                        isValid = false;
                    }
                });

            } else if (option2) {
                // Validate all visible elements in the form
                var elementIds = [
                    '#txt_lotslipqr',
                    '#txt_pkg',
                    '#txt_device',
                    '#txt_deki_inspector',
                    '#txt_lotno',
                    '#keepsample-select',
                    '#txt_deki_ks_qty',
                    '#txt_deki_pn',
                    '#txt_deki_n',
                    //'#txt_deki_remarks',
                    '#defect-select',
                    '#txt_deki_defect_details',
                    '#feedback-select',
                    '#rankmode-select',
                    '#feedbackprocess-select',
                    '#floor-select',
                    '#txt_deki_cavity',
                    '#issued-select',
                    //'#txt_deki_tr',
                    '#process-select',
                    '#location-select',
                    '#defecttype-select'
                ];

                elementIds.forEach(function (id) {
                    var element = $(id);
                    if (element.length && !validateElement(element)) {
                        isValid = false;
                    }
                });
            }
            console.log("isvalid: ", isValid, ", option: 1:", option1, " 2:", option2);
            if (isValid) {

                Swal.fire({
                    icon: "question",
                    title: "Save changes?",
                    showCancelButton: true,
                    confirmButtonText: "Save",
                }).then((result) => {

                    if (result.isConfirmed) {

                        populateselects();
                        clearValidationClasses();
                        validateForm();
                        update_addlot();
                        load_chart();
                        load_chart1();


                    }

                });
            }
        }

    });
</script>
