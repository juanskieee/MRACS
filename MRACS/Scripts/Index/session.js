    var isdisabled;
    function user_permission(param_department, skipDekiLoad) {
        if (param_department !== 'DEKI') clearDekiOverdueWarning();
        //RESTRICTION WIP
        if (param_department === 'DEKI') {
            $('#deki-overdue-view').removeClass('d-none');
            isdisabled = "no";
            $('#open_mdladdlot').removeClass('disabled').prop('disabled', false);
            $('#open_deki').removeClass('visually-hidden');
            $('#open_mdladdlot1').addClass('visually-hidden');
            $('#open_status').addClass('visually-hidden');
            $('#open_mdldone').addClass('visually-hidden');
            $('#open_mdlshipping').addClass('visually-hidden');
            $('#open_mdlShippingUrgent').addClass('visually-hidden');
            $('#tab_deki').removeClass('visually-hidden');
            $('#tab_addlot').addClass('visually-hidden');

            // Login reloads the page; session restore will load DEKI data.
            if (!skipDekiLoad) loadNormalOnce();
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
            isdisabled = "yes";
            $('#open_mdladdlot').removeClass('disabled').prop('disabled', false);

            // Hide all other modals and show only shipping
            $('#open_deki').addClass('visually-hidden');
            $('#open_mdladdlot1').addClass('visually-hidden');
            $('#open_status').removeClass('visually-hidden');
            $('#open_mdldone').removeClass('visually-hidden');
            $('#open_mdlshipping').removeClass('visually-hidden');
            $('#open_mdlShippingUrgent').removeClass('visually-hidden'); // Show only shipping modal

            $('#open_mdladdlot1').removeClass('active');
            $('#open_status').removeClass('active');
            $('#open_mdldone').removeClass('active');
            $('#open_mdlShippingUrgent').removeClass('active');
            $('#open_deki').removeClass('active');
            $('#open_mdlshipping').addClass('active');

            // Hide all other tabs and show only shipping tab
            $('#tab_deki').addClass('visually-hidden');
            $('#tab_addlot').addClass('visually-hidden');
            $('#tab_statuslot').addClass('visually-hidden');
            $('#tab_donelots').addClass('visually-hidden');
            $('#tab_shipping').removeClass('visually-hidden'); // Make sure this tab exists
            $('#tab_shippingUrgentLot').addClass('visually-hidden');
            get_shipping_status();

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
            $('#open_mdlShippingUrgent').removeClass('visually-hidden');
            $('#open_mdlShippingPrio').addClass('visually-hidden');
            $('#tab_deki').addClass('visually-hidden');
            $('#tab_addlot').removeClass('visually-hidden');

            loadRankOnce();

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


    $('#open_mdlShippingPrio').on('click', function () {
        Swal.fire({
            title: 'Add Priority Lot',
            input: 'text',
            inputLabel: 'Lot Number',
            inputPlaceholder: 'Enter lot number',
            showCancelButton: true,
            confirmButtonText: 'Add Lot',
            cancelButtonText: 'Cancel',
            confirmButtonColor: '#26648E',
            inputAttributes: {
                maxlength: 50,
                autocapitalize: 'characters',
                autocomplete: 'off'
            },
            inputValidator: function (value) {
                if (!value || !value.trim()) {
                    return 'Please enter a lot number.';
                }
            }
        }).then(function (result) {
            if (!result.isConfirmed) return;

            var lotnumber = result.value.trim().toUpperCase();

            $.ajax({
                type: "POST",
                url: "../Loads/loadshipping.aspx/AddPrioLot",
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                data: JSON.stringify({
                    lotnumber: lotnumber
                }),
                success: function (response) {
                    var resultData = response.d || response;

                    Swal.fire({
                        icon: resultData.success ? 'success' : 'warning',
                        title: resultData.success ? 'Priority Lot Added' : 'Unable to Add Lot',
                        text: resultData.message,
                        confirmButtonColor: '#26648E'
                    });

                    if (resultData.success && $.fn.DataTable.isDataTable('#tblShPrioLot')) {
                        $('#tblShPrioLot').DataTable().ajax.reload(null, false);
                    }
                },
                error: function (xhr, status, error) {
                    Swal.fire({
                        icon: 'error',
                        title: 'Error occurred',
                        text: xhr.responseJSON?.Message || xhr.responseText || error || 'Unable to add priority lot.',
                        confirmButtonColor: '#26648E'
                    });
                }
            });
        });
    });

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
                unload_spinner(); //Added By 13999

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
                    user_permission(response.department, true);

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
                    // Revised By 13999
                    // Change from Toast To Swal
                    Swal.fire({
                        icon: "success",
                        title: "Welcome back!",
                        text: fname + " " + lname
                    }).then(() => {
                        location.reload(); // Moved The Reload Here, To Run Everything Above The Swal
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
                unload_spinner(); //Moved Here By 13999
            }
        });
    }

