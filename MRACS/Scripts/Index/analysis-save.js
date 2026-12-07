    function checkImageExists(basePath, imgno) {
        console.log("STARTING TO RETRIEVE IMAGE");
        var filePrefix = basePath.substring(basePath.lastIndexOf('/') + 1);
        var imagePath = new URL(
            "Uploaded_Evidence/" + filePrefix + imgno + ".png",
            baseurl
        ).href;
        var previewImage = new Image();

        previewImage.onload = function () {
            var newImagePath = imagePath + "?t=" + new Date().getTime();
            $("#png_imgUpload_" + imgno).attr("src", newImagePath);
            console.log("Image found:", newImagePath);
        };
        previewImage.onerror = function () {
            console.log("Image not found, using default.");
            $("#png_imgUpload_" + imgno).attr("src", "../../Assets/Images/default.png");
        };
        previewImage.src = imagePath + "?t=" + new Date().getTime();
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
        var data = JSON.stringify($("#frm_editpinashi").find(":input").serializeJSON());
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
                var isSaved = false;
                if (response.d == 'VISUAL') {
                    isSaved = true;
                    Swal.fire({
                        icon: "success",
                        title: "Successfully saved!",
                        text: "DEKI VISUAL Inspection Saved.",
                    });
                } else if (response.d == 'XRAY') {
                    isSaved = true;
                    Swal.fire({
                        icon: "success",
                        title: "Successfully saved!",
                        text: "PNASHI NG XRAY Saved.",
                    });
                } else if (response.d == 'SAT') {
                    isSaved = true;
                    Swal.fire({
                        icon: "success",
                        title: "Successfully Saved!",
                        text: "PNASHI NG SAT Saved.",
                    });
                } else if (response.d == 'DECAP') {
                    isSaved = true;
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
                    isSaved = true;
                    saveToDB();
                    //checkLotNumberAndSave()

                } else {

                    Swal.fire({
                        icon: "error",
                        title: "Error Occurred!",
                        text: response.d,
                    });
                }

                if (isSaved) {
                    $('#frm_editpinashi').find('input').each(function () {
                        $(this).removeClass('is-valid');
                        $(this).removeClass('is-invalid');
                    });
                    $('#frm_editpinashi input[type="text"], #frm_editpinashi input[type="number"]').val('');
                    $('#mdl_visual_deki').modal('hide');
                    get_all();
                }
            },
            error: function (xhr, status, error) {
                Swal.fire({
                    icon: "error",
                    title: "Save failed",
                    text: xhr.responseText || error,
                });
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
