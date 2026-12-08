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
            formData.append("current_lotno", current_lotno);

            $.ajax({
                url: '../../Services/UploadHandler.ashx',
                type: 'POST',
                async: false,
                contentType: false,
                processData: false,
                data: formData,
                success: function (response) {




                    //var newImagePath = "http://172.26.220.59/mracs/Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_" + imgnoparam + ".png" + "?t=" + new Date().getTime();

                    var newImagePath = new URL(
                        "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_" + imgnoparam + ".png",
                        baseurl
                    ).href + "?t=" + new Date().getTime();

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

    $('#txt_lotslipqr').on('keydown', function (event) {
        if (event.key === 'Enter' || event.which === 13) {
            // A scanner's Enter must not activate another button in the shared server form.
            event.preventDefault();
            event.stopImmediatePropagation();
            if (event.repeat || !$('#mdl_addlotlbl').hasClass('show')) return;
            var lotqrdata = $(this).val();
            if (lotqrdata.length === 252) {

                lotdata(lotqrdata);
                $('#keepsample-select').focus();

            } else if (lotqrdata.length === 50) {

                var warning = chigiridata(lotqrdata);
                if (warning) {
                    warning.then(function () {
                        $('#keepsample-select').focus();
                    });
                } else {
                    $('#keepsample-select').focus();
                }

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
        var device = lotqrdata.substring(0, 20).trim(); // Trim spaces
        var pkg = lotqrdata.substring(40, 50);
        var lotno = lotqrdata.substring(20, 30);

        $('#txt_device').val(device);
        $('#txt_pkg').val(pkg);
        $('#txt_lotno').val(lotno);
        $('#txt_proccesedby').val(empno);

        var importantDevices = ["BV1HB045EFJ-C", "BD450S2EFJ-C", "BD850M5WEFJ-C", "BD900M5WEFJ-C",
            "BD950M5EFJ-C", "BV1LF080EFJ-C", "BV1HL045EFJ-C", "BV1LB025EFJ-C",
            "BV1HJC45EFJ-C", "NV1HJ180EFJ-C", "BD42530UEFJ-C", "BV1HB040EFJ-C",
            "BV1HB045EFJ-C", "BV1LE080EFJ-C", "BV1LE250EFJ-C"];

        // This Chigiri device requires an additional lead cut residue inspection.
        if (device === "DDB450M2EFJ-H") {
            return Swal.fire({
                icon: "warning",
                title: "WARNING!!!",
                text: "NEED OS NG & FTNG LEAD CUT RESIDUE INSPECTION @ 80X MAGNIFICATION",
                color: "#dc3545",
                confirmButtonText: "OK",
                allowOutsideClick: false,
                allowEscapeKey: false,
                returnFocus: false
            });
        }

        if (importantDevices.includes(device)) {
            return Swal.fire({
                icon: "warning",
                title: "IPD Device!",
                text: "Device " + device + " is marked as IPD.",
                confirmButtonText: "OK"
            });
        }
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

    }

    // Bootstrap finishes its focus trap after the modal transition.
    $('#mdl_addlotlbl').on('shown.bs.modal', function () {
        if (!$('#btn_addlot').hasClass('visually-hidden')) {
            $('#txt_lotslipqr').focus();
        }
    });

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
            $('#deki_dateupdated').text('N/A');
            $('#deki_dateupdated_container').addClass('d-none');
            $('#mdl_addlotlbl').modal('show');

            if ($('#txt_lotno').val() === '') {

                $('#txt_deki_inspector').val(empno);
                $('#png_imgUpload_28').attr('src', '../../Assets/Images/default.png');
                $('#png_imgUpload_29').attr('src', '../../Assets/Images/default.png');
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

    // MRACS uses AJAX for every save; never submit the outer Web Forms form.
    $('#form1').on('submit', function (event) {
        event.preventDefault();
        event.stopImmediatePropagation();
        return false;
    });

    $('#btn_addlot').click(function (event) {
        event.preventDefault();
        event.stopImmediatePropagation();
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
        if (isValid) {
            save_data();
            addlot();
        }
    });

    // Revised By 13999
    // Added AJAX Credentials Clearing For New Sessions
    // Added Confirmation Modal Values
    $('#btn_show_loginmodal').click(function () {
        if ($(this).text().trim() === "Login") {
            if (!fname && !lname) {
                $('#staticBackdrop').modal('show');

            } else {
                //donothing
            }
        } else if ($(this).text().trim() === "Logout") {
            $('#logoutUser').text(fname + ' ' + lname);
            $('#logoutModal').modal('show');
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

    });

