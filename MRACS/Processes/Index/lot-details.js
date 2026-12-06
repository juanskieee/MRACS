    var dekikeepsamplingfromresponse;

    function get_deki_data(lot_param, keepsample_param) {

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
            // Change the contents of another element based on the hovered item
            switch (itemName) {
                case 'Edit Pnashi NG':
                    console.log("The Data is " + p_deki);
                    console.log("The Data is " + p_xray);
                    console.log("The Data is " + p_sat);
                    console.log("The Data is " + p_decap);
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
                        $(mapping.btnId).addClass('visually-hidden');
                    } else {
                        $(mapping.btnId).removeClass('visually-hidden');
                    }
                });
            }
        });
    }
