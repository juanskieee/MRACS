    $(document).ready(function () {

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

        //get_all_normal();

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
            // loadFilters();
            get_all();
            get_lot_status();
            get_lot_status_DONE();
            adjustModalSize();
        });

        $('#txt_lotno_edit').on('input', function () {
            this.value = this.value.toUpperCase();
            $('#clear-search1').toggle(this.value.length > 0);
        });

        $('#txt_lotno_edit').on('keydown', function (event) {
            if (event.key === 'Enter' || event.which === 13) {
                event.preventDefault();
                event.stopImmediatePropagation();
                if (event.repeat || !$('#mdl_editlotlbl').hasClass('show') || $('#mdl_addlotlbl').is(':visible')) return;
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
            // Do not open Edit Flow on top of an active Add/Edit Lot modal.
            if ($('#mdl_addlotlbl').is(':visible')) return;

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
            //loadFilters();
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

        function formatPrioLotDate(data) {
            if (!data) return '';

            var aspNetDateMatch = /\/Date\((-?\d+)/.exec(data);
            var date = aspNetDateMatch ? new Date(parseInt(aspNetDateMatch[1], 10)) : new Date(data);

            if (isNaN(date.getTime())) return data;

            var pad = function (value) {
                return String(value).padStart(2, '0');
            };

            return date.getFullYear() + '-' +
                pad(date.getMonth() + 1) + '-' +
                pad(date.getDate()) + ' ' +
                pad(date.getHours()) + ':' +
                pad(date.getMinutes()) + ':' +
                pad(date.getSeconds());
        }

        function loadPrioLots() {

            $('#tblShPrioLot').DataTable({
                destroy: true,
                processing: true,
                scrollX: true,
                ajax: {
                    url: '../Loads/loadshipping.aspx/GetPrioLots',
                    type: 'POST',
                    contentType: 'application/json; charset=utf-8',
                    data: function () {
                        return JSON.stringify({
                            floorFilter: getFloorFilter('#sh-priority-floor-filter')
                        });
                    },
                    dataSrc: function (json) {
                        var payload = json && json.d
                            ? (typeof json.d === 'string' ? JSON.parse(json.d) : json.d)
                            : json;

                        if (!payload || !Array.isArray(payload.data)) {
                            console.warn('Unexpected priority lot payload:', json);
                            return [];
                        }

                        return payload.data;
                    }
                },
                columns: [
                    { data: 'id', title: 'ID' },
                    { data: 'lotnumber', title: 'Lot Number' },
                    { data: 'device', title: 'Device' },
                    { data: 'pkg', title: 'Package' },
                    { data: "qty", title: "QTY" },
                    { data: "status", title: "Status" },
                    { data: 'dateadded', title: 'Date Added', render: formatPrioLotDate }, //Added by 13999
                    {
                        title: 'Action',
                        data: null,
                        render: function (data, type, row) {

                            var disabled = row.canRemove ? '' : 'disabled';
                            var btnClass = row.canRemove
                                ? 'btn btn-success'
                                : 'btn btn-secondary';

                            return '<button type="button" class="' + btnClass + '" ' + disabled +
                                ' onclick="showRemoveModal(\'' + row.lotnumber + '\')">' +
                                'Remove</button>';
                        }
                    }                                                                       //Up to Here
                ]
            });
        }

        // Initially Hide All Tabs
        $('#open_mdladdlot1').removeClass('active');
        $('#open_mdldone').removeClass('active');
        $('#open_mdlshipping').removeClass('active');
        $('#open_status').removeClass('active');
        $('#open_mdlShippingUrgent').removeClass('active');
        $('#open_deki').removeClass('active');

        $('#tab_addlot').removeClass('visually-hidden');
        $('#tab_statuslot').addClass('visually-hidden');
        $('#tab_donelots').addClass('visually-hidden');
        $('#tab_shipping').addClass('visually-hidden');
        $('#tab_shippingUrgentLot').addClass('visually-hidden');
        $('#tab_deki').addClass('visually-hidden');

        //Revised By 13999 
        //Added Login verification
        $('#open_mdladdlot1').click(function () {

            if (!fname && !lname) {
                Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!"
            });
                return;
            }

            $('#chartSwitchContainer').show();  // Added By 13999 To Only Show Chart Switch Button On Pages It's Needed
            $('#open_mdladdlot1').addClass('active');
            $('#open_mdldone').removeClass('active');
            $('#open_mdlshipping').removeClass('active');
            $('#open_mdlShippingUrgent').removeClass('active');
            $('#open_status').removeClass('active');
            $('#open_deki').removeClass('active');

            $('#tab_addlot').removeClass('visually-hidden');
            $('#tab_statuslot').addClass('visually-hidden');
            $('#tab_donelots').addClass('visually-hidden');
            $('#tab_shipping').addClass('visually-hidden');
            $('#tab_shippingUrgentLot').addClass('visually-hidden');
            $('#tab_deki').addClass('visually-hidden');
            loadRankOnce();
            //loadFilters();
            clear_checkbox();
            renderVisibleCharts();

        });

        //Revised By 13999 
        //Added Login verification
        $('#open_mdldone').click(function () {
            
            if (!fname && !lname) {
                Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!"
            });
                return;
            }
            $('#chartSwitchContainer').hide();  // Added By 13999 To Hide Chart Switch Button On Pages It Wasn't Needed
            $('#open_mdladdlot1').removeClass('active');
            $('#open_mdldone').addClass('active');
            $('#open_mdlshipping').removeClass('active');
            $('#open_mdlShippingUrgent').removeClass('active');
            $('#open_status').removeClass('active');
            $('#open_deki').removeClass('active');

            $('#tab_addlot').addClass('visually-hidden');
            $('#tab_statuslot').addClass('visually-hidden');
            $('#tab_donelots').removeClass('visually-hidden');
            $('#tab_shipping').addClass('visually-hidden');
            $('#tab_shippingUrgentLot').addClass('visually-hidden');
            $('#tab_deki').addClass('visually-hidden');
            get_lot_status_DONE();
        });

        //Revised By 13999 
        //Added Login verification
        $('#open_mdlshipping').click(function () {
            
            if (!fname && !lname) {
                Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!"
            });
                return;
            }
            $('#chartSwitchContainer').hide();  // Added By 13999 To Hide Chart Switch Button On Pages It Wasn't Needed
            $('#open_mdladdlot1').removeClass('active');
            $('#open_mdldone').removeClass('active');
            $('#open_mdlshipping').addClass('active');
            $('#open_mdlShippingUrgent').removeClass('active'); //Added by 13999
            $('#open_status').removeClass('active');
            $('#open_deki').removeClass('active');

            $('#tab_addlot').addClass('visually-hidden');
            $('#tab_statuslot').addClass('visually-hidden');
            $('#tab_donelots').addClass('visually-hidden');
            $('#tab_shipping').removeClass('visually-hidden');
            $('#tab_shippingUrgentLot').addClass('visually-hidden');
            $('#tab_deki').addClass('visually-hidden');
            get_shipping_status();
        });

        //Revised By 13999 
        //Added Login verification
        $('#open_status').click(function () {

            if (!fname && !lname) {
                Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!"
            });
                return;
            }

            $('#chartSwitchContainer').hide();  // Added By 13999 To Hide Chart Switch Button On Pages It Wasn't Needed
            $('#open_mdladdlot1').removeClass('active');
            $('#open_mdldone').removeClass('active');
            $('#open_mdlshipping').removeClass('active');
            $('#open_status').addClass('active');
            $('#open_deki').removeClass('active');
            $('#open_mdlShippingUrgent').removeClass('active') //Added by 13999

            $('#tab_addlot').addClass('visually-hidden');
            $('#tab_statuslot').removeClass('visually-hidden');
            $('#tab_donelots').addClass('visually-hidden');
            $('#tab_shipping').addClass('visually-hidden');
            $('#tab_shippingUrgentLot').addClass('visually-hidden');
            $('#tab_deki').addClass('visually-hidden');
            get_lot_status();
        });
        
        //Revised By 13999 
        //Added Login verification
        $('#open_deki').click(function () {

            if (!fname && !lname) {
                Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!"
            });
                return;
            }

            $('#chartSwitchContainer').hide();  // Added By 13999 To Hide Chart Switch Button On Pages It Wasn't Needed
            $('#open_mdladdlot1').removeClass('active');
            $('#open_mdldone').removeClass('active');
            $('#open_mdlshipping').removeClass('active');
            $('#open_status').removeClass('active');
            $('#open_deki').addClass('active');

            $('#tab_addlot').addClass('visually-hidden');
            $('#tab_statuslot').addClass('visually-hidden');
            $('#tab_donelots').addClass('visually-hidden');
            $('#tab_shipping').addClass('visually-hidden');
            $('#tab_shippingUrgentLot').addClass('visually-hidden');
            $('#tab_deki').removeClass('visually-hidden');
            loadNormalOnce();
            renderVisibleCharts();
        });

        //Revised By 13999
        //Added Login Verification
        //Added By 13486 - for sh urgent lot
        $('#open_mdlShippingUrgent').click(function () {
            
            if (!fname && !lname) {
                Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!"
            });
                return;
            }

            $('#chartSwitchContainer').hide();  // Added By 13999 To Hide Chart Switch Button On Pages It Wasn't Needed 
            $('#open_mdladdlot1').removeClass('active');
            $('#open_mdldone').removeClass('active');
            $('#open_mdlshipping').removeClass('active');
            $('#open_status').removeClass('active');
            $('#open_deki').removeClass('active');
            $('#open_mdlShippingUrgent').addClass('active');

            $('#tab_addlot').addClass('visually-hidden');
            $('#tab_statuslot').addClass('visually-hidden');
            $('#tab_donelots').addClass('visually-hidden');
            $('#tab_shipping').addClass('visually-hidden');
            $('#tab_shippingUrgentLot').removeClass('visually-hidden');
            $('#tab_deki').addClass('visually-hidden');
            loadPrioLots();
        });

        load_spinner();
        $.ajax({

            type: "POST",
            url: "index.aspx",
            data: { __EVENTTARGET: "checkSession" },
            success: function (response) {
                unload_spinner();
                if (response.success) {
                    fname = response.fname;
                    lname = response.lname;
                    empno = response.empno;
                    department = response.department;

                    $('#txt_empno').text(empno);
                    $('#txt_name').text(fname + ' ' + lname);
                    $('#user_avatar').text(                     // Added By 13999 To Show First And Last Name Initials
                        fname.charAt(0).toUpperCase() +
                        lname.charAt(0).toUpperCase()
                    );                    
                    $('#txt_dept').text(department);

                    user_permission(response.department);

                    $('#btn_show_loginmodal').text("Logout");
                    $('#staticBackdrop').modal('hide');

                } else {
                }
            },
            error: function (xhr, status, error) {
                unload_spinner();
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
            
            if (!fname && !lname) { // Added This Because There Are two Seperate Handlers, The Other Is On Line 2537
                return;
            }
            
            $('#mytbl_wrapper').each(function () {
                $(this).removeClass('visually-hidden');
                //$(this).addClass('visually-hidden');
            });

            $('#mytbl1_wrapper').each(function () {
                //$(this).removeClass('visually-hidden');
                $(this).addClass('visually-hidden');
            });

            get_all();
            //loadFilters();
        });

        //for pnash images
        $("#png_imgUpload_1").dblclick(function () {

            imgno = "1";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_2").dblclick(function () {

            imgno = "2";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_3").dblclick(function () {

            imgno = "3";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_4").dblclick(function () {

            imgno = "4";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        //for os ng images
        $("#png_imgUpload_5").dblclick(function () {

            imgno = "5";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_6").dblclick(function () {

            imgno = "6";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_7").dblclick(function () {

            imgno = "7";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_8").dblclick(function () {

            imgno = "8";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_9").dblclick(function () {

            imgno = "9";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_10").dblclick(function () {

            imgno = "10";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_11").dblclick(function () {

            imgno = "11";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_12").dblclick(function () {

            imgno = "12";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_13").dblclick(function () {

            imgno = "13";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_14").dblclick(function () {

            imgno = "14";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_15").dblclick(function () {

            imgno = "15";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_16").dblclick(function () {

            imgno = "16";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_17").dblclick(function () {

            imgno = "17";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_18").dblclick(function () {

            imgno = "18";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_19").dblclick(function () {

            imgno = "19";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_20").dblclick(function () {

            imgno = "20";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_21").dblclick(function () {

            imgno = "21";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_22").dblclick(function () {

            imgno = "22";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_23").dblclick(function () {

            imgno = "23";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_24").dblclick(function () {

            imgno = "24";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_25").dblclick(function () {

            imgno = "25";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_26").dblclick(function () {

            imgno = "26";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_27").dblclick(function () {

            imgno = "27";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_28").dblclick(function () {

            imgno = "28";
            $("#fileInput" + imgno).click();
            uploadimg(imgno);
        });

        $("#png_imgUpload_29").dblclick(function () {

            imgno = "29";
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

