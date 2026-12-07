    function edit_qty_form(lot_param, keepsample_param, status_param) { // get qty details 
        $.ajax({
            url: 'index.aspx/edit_qty_func',
            type: 'POST',
            dataType: "JSON",
            data: JSON.stringify({ lotnumber: lot_param, keepsample: keepsample_param, status: status_param }),
            contentType: 'application/json; charset=utf-8',
            success: function (response) {
                $('#txt_qty').val(response.d && response.d.length ? response.d[0].qty : '');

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
        $('#txt_keepsample_qty').val(keepsample_param);
        $('#txt_status_qty').val(status_param);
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

    function update_qty_data() {
        var url = 'index.aspx/update_qty_data';
        var data = {
            txt_lotno_qty: $("#txt_lotno_qty").val(),
            txt_keepsample_qty: $("#txt_keepsample_qty").val(),
            txt_status_qty: $("#txt_status_qty").val(),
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

                if (response.d == 'SAVED TO DB') {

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
        currentmodal1 = cm;

        const actualQtyLabels = {
            png: 'PNASHI NG Actual Qty.',
            osng: 'OS NG Actual Qty.',
            ft_a1: 'FT A1 NG Actual Qty.',
            ft_a2: 'FT A2 NG Actual Qty.',
            ft_a3: 'FT A3 NG Actual Qty.',
            ft_a4: 'FT A4 NG Actual Qty.',
            ft_a5: 'FT A5 NG Actual Qty.',
            tp: 'TP NG with QAT Actual Qty.',
            tp1: 'TP NG DEKI Actual Qty.',
            tpm: 'TP MECHA NG Actual Qty.'
        };
        $('#lbl_png_actqty').text(actualQtyLabels[cm] || 'Actual Qty.');

        // List of all elements to reset visibility
        const allElements = [
            '#pnash_xray_user', '#pnash_sat_user', '#pnash_decap_user',
            '#txt_png_aucut', '#txt_png_shori', '#txt_png_wbnashi',
            '#txt_png_pnashi', '#txt_png_good', '#txt_png_defect',
            '#img1', '#img2', '#img3', '#img4', '#img5', '#img6'
        ];

        // Reset visibility for all elements
        allElements.forEach(id => {
            $(id).removeClass('visually-hidden');
            $(id).closest('.form-floating').removeClass('visually-hidden'); // for inputs
        });

        // Apply condition-specific logic
        if (cm === "png" || cm === "osng") {
            // All elements are already visible from reset
            // No additional hiding needed
        }

        else if (["ft_a1", "ft_a2", "ft_a3", "ft_a4", "ft_a5"].includes(cm)) {
            $('#pnash_xray_user').addClass('visually-hidden');

            // Hide input groups including labels
            $('#txt_png_aucut').closest('.form-floating').addClass('visually-hidden');
            $('#txt_png_shori').closest('.form-floating').addClass('visually-hidden');
            $('#txt_png_wbnashi').closest('.form-floating').addClass('visually-hidden');
            $('#txt_png_pnashi').closest('.form-floating').addClass('visually-hidden');
            $('#txt_png_good').closest('.form-floating').addClass('visually-hidden');
            //$('#txt_png_defect').closest('.form-floating').addClass('visually-hidden');

            $('#img2').addClass('visually-hidden');
        }

        else if (cm === "tp") {
            $('#pnash_xray_user').addClass('visually-hidden');
            $('#pnash_decap_user').addClass('visually-hidden');

            $('#img1').addClass('visually-hidden');
            $('#img2').addClass('visually-hidden');
            $('#img4').addClass('visually-hidden');
        }

        else if (cm === "tp1" || cm === "tpm") {
            $('#pnash_xray_user').addClass('visually-hidden');
            $('#pnash_sat_user').addClass('visually-hidden');
            $('#pnash_decap_user').addClass('visually-hidden');

            $('#img2').addClass('visually-hidden');
            $('#img3').addClass('visually-hidden');
            $('#img4').addClass('visually-hidden');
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

            $('#analysis_dateupdated').text('N/A');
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

                    $('#txt_png_decap_pn').val(data.d[0].png_decap_pn);
                    $('#txt_png_decap_n').val(data.d[0].png_decap_n);

                    $('#txt_png_sat_pn').val(data.d[0].png_sat_pn);
                    $('#txt_png_sat_n').val(data.d[0].png_sat_n);

                    $('#txt_png_v_pn').val(data.d[0].png_v_pn);
                    $('#txt_png_v_n').val(data.d[0].png_v_n);

                    $('#txt_png_xray_pn').val(data.d[0].png_xray_pn);
                    $('#txt_png_xray_n').val(data.d[0].png_xray_n);

                    $('#txt_png_lotnumber').val(data.d[0].lotnumber);
                    $('#analysis_dateupdated').text(data.d[0].dateupdated || 'N/A');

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

                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "1");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "2");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "3");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "4");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "5");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "6");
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

            $('#analysis_dateupdated').text('N/A');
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

                    current_modal = "osng";
                    $('#txt_png_save').val(current_modal);
                    modal_displays($('#txt_png_save').val());


                    $('#mdl_editpinashilbl').text("Edit OS NG");

                    $('#txt_png_actqty').val(data.d[0].ong_actqty);

                    $('#txt_png_decap_pn').val(data.d[0].ong_decap_pn);
                    $('#txt_png_decap_n').val(data.d[0].ong_decap_n);

                    $('#txt_png_sat_pn').val(data.d[0].ong_sat_pn);
                    $('#txt_png_sat_n').val(data.d[0].ong_sat_n);

                    $('#txt_png_v_pn').val(data.d[0].ong_v_pn);
                    $('#txt_png_v_n').val(data.d[0].ong_v_n);

                    $('#txt_png_xray_pn').val(data.d[0].ong_xray_pn);
                    $('#txt_png_xray_n').val(data.d[0].ong_xray_n);

                    $('#txt_png_lotnumber').val(data.d[0].lotnumber);
                    $('#analysis_dateupdated').text(data.d[0].dateupdated || 'N/A');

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

                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "1");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "2");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "3");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "4");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "5");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "6");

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

            $('#analysis_dateupdated').text('N/A');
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

                    $('#txt_png_decap_pn').val(data.d[0].ft_a1_decap_pn);
                    $('#txt_png_decap_n').val(data.d[0].ft_a1_decap_n);

                    $('#txt_png_sat_pn').val(data.d[0].ft_a1_sat_pn);
                    $('#txt_png_sat_n').val(data.d[0].ft_a1_sat_n);

                    $('#txt_png_v_pn').val(data.d[0].ft_a1_v_pn);
                    $('#txt_png_v_n').val(data.d[0].ft_a1_v_n);


                    $('#txt_png_lotnumber').val(data.d[0].lotnumber);
                    $('#analysis_dateupdated').text(data.d[0].dateupdated || 'N/A');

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

                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "1");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "2");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "3");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "4");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "5");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "6");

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
            $('#analysis_dateupdated').text('N/A');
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
                    $('#txt_png_decap_pn').val(data.d[0].ft_a2_decap_pn);
                    $('#txt_png_decap_n').val(data.d[0].ft_a2_decap_n);
                    $('#txt_png_sat_pn').val(data.d[0].ft_a2_sat_pn);
                    $('#txt_png_sat_n').val(data.d[0].ft_a2_sat_n);
                    $('#txt_png_v_pn').val(data.d[0].ft_a2_v_pn);
                    $('#txt_png_v_n').val(data.d[0].ft_a2_v_n);
                    $('#txt_png_lotnumber').val(data.d[0].lotnumber);
                    $('#analysis_dateupdated').text(data.d[0].dateupdated || 'N/A');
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

                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "1");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "2");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "3");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "4");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "5");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "6");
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
            $('#analysis_dateupdated').text('N/A');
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
                    $('#txt_png_decap_pn').val(data.d[0].ft_a3_decap_pn);
                    $('#txt_png_decap_n').val(data.d[0].ft_a3_decap_n);
                    $('#txt_png_sat_pn').val(data.d[0].ft_a3_sat_pn);
                    $('#txt_png_sat_n').val(data.d[0].ft_a3_sat_n);
                    $('#txt_png_v_pn').val(data.d[0].ft_a3_v_pn);
                    $('#txt_png_v_n').val(data.d[0].ft_a3_v_n);
                    $('#txt_png_lotnumber').val(data.d[0].lotnumber);
                    $('#analysis_dateupdated').text(data.d[0].dateupdated || 'N/A');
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

                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "1");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "2");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "3");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "4");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "5");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "6");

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
            $('#analysis_dateupdated').text('N/A');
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
                    $('#txt_png_decap_pn').val(data.d[0].ft_a4_decap_pn);
                    $('#txt_png_decap_n').val(data.d[0].ft_a4_decap_n);
                    $('#txt_png_sat_pn').val(data.d[0].ft_a4_sat_pn);
                    $('#txt_png_sat_n').val(data.d[0].ft_a4_sat_n);
                    $('#txt_png_v_pn').val(data.d[0].ft_a4_v_pn);
                    $('#txt_png_v_n').val(data.d[0].ft_a4_v_n);
                    $('#txt_png_lotnumber').val(data.d[0].lotnumber);
                    $('#analysis_dateupdated').text(data.d[0].dateupdated || 'N/A');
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

                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "1");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "2");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "3");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "4");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "5");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "6");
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
            $('#analysis_dateupdated').text('N/A');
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
                    $('#txt_png_decap_pn').val(data.d[0].ft_a5_decap_pn);
                    $('#txt_png_decap_n').val(data.d[0].ft_a5_decap_n);
                    $('#txt_png_sat_pn').val(data.d[0].ft_a5_sat_pn);
                    $('#txt_png_sat_n').val(data.d[0].ft_a5_sat_n);
                    $('#txt_png_v_pn').val(data.d[0].ft_a5_v_pn);
                    $('#txt_png_v_n').val(data.d[0].ft_a5_v_n);
                    $('#txt_png_lotnumber').val(data.d[0].lotnumber);
                    $('#analysis_dateupdated').text(data.d[0].dateupdated || 'N/A');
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

                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "1");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "2");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "3");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "4");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "5");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "6");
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
            $('#analysis_dateupdated').text('N/A');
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
                    $('#txt_png_sat_pn').val(data.d[0].tp_sat_pn);
                    $('#txt_png_sat_n').val(data.d[0].tp_sat_n);
                    $('#txt_png_v_pn').val(data.d[0].tp_v_pn);
                    $('#txt_png_v_n').val(data.d[0].tp_v_n);
                    $('#txt_png_lotnumber').val(data.d[0].lotnumber);
                    $('#analysis_dateupdated').text(data.d[0].dateupdated || 'N/A');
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

                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "1");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "2");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "3");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "4");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "5");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "6");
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
            $('#analysis_dateupdated').text('N/A');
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
                    $('#txt_png_actqty').val(data.d[0].tp_actqty1);
                    $('#txt_png_v_pn').val(data.d[0].tp_v_pn1);
                    $('#txt_png_v_n').val(data.d[0].tp_v_n1);
                    $('#txt_png_lotnumber').val(data.d[0].lotnumber);
                    $('#analysis_dateupdated').text(data.d[0].dateupdated || 'N/A');
                    $('#txt_png_analysisby').val(empno);
                    $('#txt_png_updated_by').val(empno);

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

                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "1");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "2");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "3");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "4");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "5");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "6");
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
            $('#analysis_dateupdated').text('N/A');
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
                    $('#txt_png_actqty').val(data.d[0].tpm_actqty);
                    $('#txt_png_v_pn').val(data.d[0].tpm_v_pn);
                    $('#txt_png_v_n').val(data.d[0].tpm_v_n);
                    $('#txt_png_lotnumber').val(data.d[0].lotnumber);
                    $('#analysis_dateupdated').text(data.d[0].dateupdated || 'N/A');
                    $('#txt_png_analysisby').val(empno);
                    $('#txt_png_updated_by').val(empno);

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

                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "1");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "2");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "3");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "4");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "5");
                    checkImageExists(baseurl + "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_", "6");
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


