// Added by 13999
// Function To Soft Delete Prio Lots
function removePrioLot() {

    $.ajax({
        type: "POST",
        url: "loadshipping.aspx/RemovePrioLot",
        contentType: "application/json; charset=utf-8",
        data: JSON.stringify({
            lotnumber: selectedLotNumber
        }),
        success: function () {

            bootstrap.Modal.getInstance(
                document.getElementById('removePrioLotModal')
            ).hide();

            $('#tblShPrioLot').DataTable().ajax.reload(null, false);

            Swal.fire({
                icon: "success",
                title: "Removed PriLot Successfully"
            }).then(() => {
                location.reload();
            });

        },
        error: function () {
            Swal.fire({
                icon: "error",
                title: "Remove PrioLot Failed"
            }).then(() => {
                location.reload();
            });        }
    });
}

// Added By 13999
// Function To Show Logout Confirmation Modal Instead Of Auto Logout
function confirmLogout() {

    $.ajax({
        type: "POST",
        url: "index.aspx",
        data: {
            __EVENTTARGET: "logout"
        },
        success: function () {

            fname = "";
            lname = "";
            empno = "";
            department = "";

            $('#txt_empno').text("Empno");
            $('#txt_name').text("Name");
            $('#txt_dept').text("Department");
            $('#btn_show_loginmodal').text("Login");
            $('#logoutModal').modal('hide');

            Swal.fire({
                icon: "info",
                title: "Logged out successfully"
            }).then(() => {
                sessionStorage.removeItem("toggleState");               // Added By 13999 Clear Saved Chart Visibility State
                $(".mychart").hide();                                   // Added By 13999 Hide All Charts Sfter Logout
                $("#flexSwitchCheckDefault").prop("checked", false);    // Added By 13999 Reset Chart Toggle Switch After Logout
                location.reload();
            });
        },
        error: function () {
            Swal.fire({
                icon: "error",
                title: "Logout Failed"
            });
        }
    });
}

// Added by 13999
// Function To Show Prio Lots Confirmation Modal Instead Of Auto Remove
var selectedLotNumber = '';
function showRemoveModal(lotnumber) {

    selectedLotNumber = lotnumber;
        $('#removeLotNumber').text(lotnumber);
        var modal = new bootstrap.Modal(
        document.getElementById('removePrioLotModal')
    );
    modal.show();
}
        
$(document).ready(function () {
        $(document).on('shown.bs.dropdown', '.dataTables_wrapper .dropdown', function (event) {
            var dropdown = $(this);
            var toggle = $(event.target);
            var menu = dropdown.children('.dropdown-menu');

            if (!menu.length || menu.data('floatingDropdown')) return;

            var placeholder = $('<span class="dropdown-menu-placeholder" aria-hidden="true"></span>')
                .css({ display: 'none' });
            menu.after(placeholder);
            menu.data('floatingDropdown', {
                parent: dropdown,
                placeholder: placeholder,
                toggle: toggle
            });
            $('body').append(menu);

            var toggleRect = toggle[0].getBoundingClientRect();
            var menuWidth = menu.outerWidth();
            var menuHeight = menu.outerHeight();
            var left = Math.max(8, Math.min(
                toggleRect.right - menuWidth,
                window.innerWidth - menuWidth - 8
            ));
            var top = toggleRect.bottom;

            if (top + menuHeight > window.innerHeight - 8) {
                top = Math.max(8, toggleRect.top - menuHeight);
            }

            menu.css({
                position: 'fixed',
                left: left + 'px',
                top: top + 'px',
                margin: 0,
                zIndex: 1080
            });
        });

        $(document).on('hidden.bs.dropdown', '.dataTables_wrapper .dropdown', function () {
            var dropdown = $(this);
            var menu = $('body > .dropdown-menu').filter(function () {
                var state = $(this).data('floatingDropdown');
                return state && state.parent[0] === dropdown[0];
            });
            var state = menu.data('floatingDropdown');

            if (!state) return;

            state.placeholder.after(menu);
            state.placeholder.remove();
            menu.removeData('floatingDropdown').removeAttr('style');
        });

        $(document).on('draw.dt', 'table.dataTable', function () {
            var table = $(this).DataTable();
            var visibleRows = table.rows({ page: 'current' }).count();
            $(this).closest('.dataTables_wrapper')
                .find('.dataTables_scrollBody')
                .toggleClass('single-row-result', visibleRows === 1);
        });

        //loadDevicesDropdown();
        //loadPackageDropdown();
        //loadFilters();

        var table = $('#mytbl4_wrapper').DataTable();

        // Custom filter function
        $.fn.dataTable.ext.search.push(function (settings, data, dataIndex) {
            var start = $('#start-date').val();
            var end = $('#end-date').val();
            var date = data[0]; // Assuming date is in the first column

            if (!start && !end) return true;

            var rowDate = new Date(date);
            var startDate = start ? new Date(start) : null;
            var endDate = end ? new Date(end) : null;

            if ((startDate && rowDate < startDate) || (endDate && rowDate > endDate)) {
                console.log("test");
                return false;

            }
            return true;
        });

        // Trigger filter on input change
        $('#start-date, #end-date').on('change', function () {
            table.draw();
        });
    });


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

    var selectedLotNumber = ''; //Added by 13999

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

    // Revised By 13999
    // Added Chart Visibility Persistence And Login Validation
    $(document).ready(function () {

        // Game Removed By 13999
        // $('#btn-game').click(function () {
        //     //window.location.href = "test.aspx";//
        //     window.location.href = "test1.aspx";

        var chartVisible = sessionStorage.getItem("toggleState") === "visible";

        // Added By 13999 - Hide Chart When No User Is Logged In
        if (typeof fname === 'undefined' || typeof lname === 'undefined') {
            chartVisible = false;
            sessionStorage.removeItem("toggleState");
        }

        $(".mychart").toggle(chartVisible);
        $("#flexSwitchCheckDefault").prop("checked", chartVisible);

        if (chartVisible) {
            setTimeout(renderVisibleCharts, 0);
        }

        $("#flexSwitchCheckDefault").change(function () {

            if (typeof fname === 'undefined' || typeof lname === 'undefined') {

                Swal.fire({
                    icon: "info",
                    title: "Uh-oh..",
                    text: "You need to login first to access this!"
                });

                $(this).prop("checked", false);

                sessionStorage.removeItem("toggleState");
                $(".mychart").hide();

                return false;
            }

            var chartVisible = $(this).is(':checked');

            $(".mychart").toggle(chartVisible);

            var toggleState = chartVisible ? "visible" : "hidden";

            sessionStorage.setItem("toggleState", toggleState);

            if (chartVisible) {
                setTimeout(renderVisibleCharts, 0);
            }

            $.ajax({
                type: "POST",
                async: false,
                url: "index.aspx/UpdateToggleState",
                data: JSON.stringify({ state: toggleState }),
                contentType: "application/json; charset=utf-8",
                dataType: "json"
            });
        });
    });

    function resizeChart(chartId) {
        var chartElement = document.getElementById(chartId);
        if (!chartElement || !$(chartElement).is(':visible')) return;

        var chart = echarts.getInstanceByDom(chartElement);
        if (chart) {
            chart.resize();
        }
    }

    function renderVisibleCharts() {
        if (!$('#flexSwitchCheckDefault').is(':checked')) return;

        if ($('#tab_addlot').is(':visible')) {
            load_chart();
        }

        if ($('#tab_deki').is(':visible')) {
            load_chart1();
        }

        resizeChart('main');
        resizeChart('main1');
    }

    function buildPieChartOptions(title, data) {
        var chartData = data.map(function (item) {
            return {
                name: item.name,
                value: Number(item.value) || 0
            };
        });
        var valuesByName = chartData.reduce(function (lookup, item) {
            lookup[item.name] = item.value;
            return lookup;
        }, {});
        var total = chartData.reduce(function (sum, item) {
            return sum + item.value;
        }, 0);

        return {
            title: {
                text: title,
                subtext: 'Total: ' + total,
                left: 'center',
                top: 6,
                textStyle: {
                    fontSize: 14,
                    fontWeight: 700
                }
            },
            tooltip: {
                trigger: 'item',
                formatter: '{b}: {c} ({d}%)'
            },
            legend: {
                type: 'scroll',
                orient: 'vertical',
                right: 8,
                top: 58,
                bottom: 12,
                itemWidth: 14,
                itemHeight: 8,
                formatter: function (name) {
                    return name + ': ' + (valuesByName[name] || 0);
                },
                textStyle: {
                    fontSize: 10,
                    overflow: 'truncate',
                    width: 145
                }
            },
            grid: {
                containLabel: true
            },
            series: [{
                name: 'Categories',
                type: 'pie',
                radius: ['32%', '58%'],
                center: ['34%', '56%'],
                avoidLabelOverlap: true,
                data: chartData,
                emphasis: {
                    itemStyle: {
                        shadowBlur: 10,
                        shadowOffsetX: 0,
                        shadowColor: 'rgba(0, 0, 0, 0.5)'
                    },
                    label: {
                        show: true,
                        formatter: '{b}: {c}',
                        fontWeight: 'bold'
                    }
                },
                label: {
                    show: true,
                    position: 'inside',
                    formatter: function (params) {
                        return params.percent >= 5 ? params.value : '';
                    },
                    color: '#ffffff',
                    fontWeight: 'bold',
                    fontSize: 10
                },
                labelLine: {
                    show: false
                }
            }]
        };
    }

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

    function resetAddLotEncodingFields() {
        $('#frm_addlot input[type="text"], #frm_addlot input[type="number"], #frm_addlot textarea')
            .not('#txt_deki_inspector')
            .val('');
        $('#frm_addlot select').not('#location-select').val('');
        clear_checkbox();
        clearValidationClasses();

        $('input[name="feedback"][value="1"]').prop('checked', true);
        $('input[name="lotType"][value="1"]').prop('checked', true);
        $('#txt_deki_inspector').val(empno);
        $('#png_imgUpload_28').attr('src', 'default.png');
        $('#png_imgUpload_29').attr('src', 'default.png');
        populateselects();
        adjustModalSize();
        checkSelectedValue();
        $('#txt_lotslipqr').focus();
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

                var separator = fileName.indexOf('?') === -1 ? '?' : '&';
                window.open(fileName + separator + 't=' + new Date().getTime(), '_blank');
            },
            error: function (xhr, status, error) {
                unload_spinner();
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

                var chartElement = document.getElementById('main');
                if (!chartElement) return;

                // Initialize ECharts instance
                var myChart = echarts.getInstanceByDom(chartElement) || echarts.init(chartElement);

                // Prepare the data in the format expected by ECharts
                // Create a new array to format the labels and values
                var formattedData = pieData.map(item => {
                    return {
                        name: item.name,
                        value: item.value
                    };
                });

                // Define chart options for the pie chart
                var option = buildPieChartOptions('Lot Status Summary Ongoing', formattedData);

                // Set the options to the chart instance
                myChart.setOption(option);
                myChart.resize();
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

                var chartElement = document.getElementById('main1');
                if (!chartElement) return;

                // Initialize ECharts instance
                var myChart = echarts.getInstanceByDom(chartElement) || echarts.init(chartElement);

                // Prepare the data in the format expected by ECharts
                // Create a new array to format the labels and values
                var formattedData = pieData.map(item => {
                    return {
                        name: item.name,
                        value: item.value
                    };
                });

                // Define chart options for the pie chart
                var option = buildPieChartOptions('DEKI Lot Status Summary', formattedData);

                // Set the options to the chart instance
                myChart.setOption(option);
                myChart.resize();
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

    function getFloorFilter(selectId) {
        var selected = $(selectId).find('option:selected');
        return selected.val() ? selected.text() : '';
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

    //added by 13486
    let rankLoaded = false;
    let normalLoaded = false;
    let filtersLoaded = false;

    function loadRankOnce() {
        if (rankLoaded) return;
        get_all();        // loadalldata
        loadFilters();
        rankLoaded = true;
    }

    function loadNormalOnce() {
        if (normalLoaded) return;
        get_all_normal(); // loadalldata_normal
        loadDevicesDropdown();
        normalLoaded = true;
    }


    $(document).ready(function () {
        console.log("READY");
        console.log("fname:", fname);
        console.log("lname:", lname);
        console.log("session:", sessionStorage.getItem("toggleState"));
        //load_special_devices();
        //load_chart();
        //load_chart1();
        ////get_all();
        //loadFilters();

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
                    url: 'loadshipping.aspx/GetPrioLots',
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

                            return '<button class="' + btnClass + '" ' + disabled +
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
            /*get_shipping_status();*/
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
                    $('#user_avatar').text(                     // Added By 13999 To Show First And Last Name Initials
                        fname.charAt(0).toUpperCase() +
                        lname.charAt(0).toUpperCase()
                    );                    
                    $('#txt_dept').text(department);

                    user_permission(response.department);

                    $('#btn_show_loginmodal').text("Logout");
                    $('#staticBackdrop').modal('hide');

                } else {
                    //console.log('Please log in.');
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
            formData.append("current_lotno", current_lotno);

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

                    var newImagePath = new URL(
                        "Uploaded_Evidence/" + current_modal + "_" + current_lotno + "_" + imgnoparam + ".png",
                        window.location.href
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

        if (importantDevices.includes(device)) {
            Swal.fire({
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

    $('#frm_addlot').on('submit', function (event) {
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
        //console.log("isvalid: ", isValid, ", option: 1:", option1, " 2:", option2);
        if (isValid) {
            //console.log("ok na po ");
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
                /* console.log('bobo mag code');*/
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
            $('#open_mdlShippingUrgent').addClass('visually-hidden');
            $('#tab_deki').removeClass('visually-hidden');
            $('#tab_addlot').addClass('visually-hidden');

            loadNormalOnce();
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

    //function user_permission(param_department) {
    //    //RESTRICTION WIP
    //    if (param_department === 'DEKI') {
    //        isdisabled = "no";
    //        $('#open_mdladdlot').removeClass('disabled').prop('disabled', false);
    //        $('#open_deki').removeClass('visually-hidden');
    //        $('#open_mdladdlot1').addClass('visually-hidden');
    //        $('#open_status').addClass('visually-hidden');
    //        $('#open_mdldone').addClass('visually-hidden');
    //        $('#open_mdlshipping').addClass('visually-hidden');

    //        $('#tab_deki').removeClass('visually-hidden');
    //        $('#tab_addlot').addClass('visually-hidden');

    //        loadNormalOnce();
    //        //@@@@@@@@@@@@@@@@@@@@@-------------PNASHI visual insp
    //        var elements1 = $('#pnash_deki_user').find('input');
    //        var elements2 = $('#pnash_xray_user').find('input');
    //        var elements3 = $('#pnash_sat_user').find('input');
    //        var elements4 = $('#pnash_decap_user').find('input');

    //        elements1.prop('readonly', false);
    //        elements2.prop('readonly', true);
    //        elements3.prop('readonly', true);
    //        elements4.prop('readonly', true);

    //        document.getElementById('png_imgUpload_1').style.pointerEvents = 'auto';
    //        document.getElementById('png_imgUpload_2').style.pointerEvents = 'none';
    //        document.getElementById('png_imgUpload_3').style.pointerEvents = 'none';
    //        document.getElementById('png_imgUpload_4').style.pointerEvents = 'none';
    //        document.getElementById('png_imgUpload_5').style.pointerEvents = 'none';
    //        document.getElementById('png_imgUpload_6').style.pointerEvents = 'none';

    //        document.getElementById('png_imgUpload_28').style.pointerEvents = 'auto';
    //        document.getElementById('png_imgUpload_29').style.pointerEvents = 'auto';
    //    }
    //    //added by -134886
    //    else if (param_department === 'SHIPPING') {
    //        isdisabled = "yes";
    //        $('#open_mdladdlot').removeClass('disabled').prop('disabled', false);

    //        // Hide all other modals and show only shipping
    //        $('#open_deki').addClass('visually-hidden');
    //        $('#open_mdladdlot1').addClass('visually-hidden');
    //        $('#open_status').removeClass('visually-hidden');
    //        $('#open_mdldone').removeClass('visually-hidden');
    //        $('#open_mdlshipping').removeClass('visually-hidden'); // Show only shipping modal

    //        // Hide all other tabs and show only shipping tab
    //        $('#tab_deki').addClass('visually-hidden');
    //        $('#tab_addlot').addClass('visually-hidden');
    //        $('#tab_shipping').removeClass('visually-hidden'); // Make sure this tab exists


    //        // Set readonly permissions
    //        var elements1 = $('#pnash_deki_user').find('input');
    //        var elements2 = $('#pnash_xray_user').find('input');
    //        var elements3 = $('#pnash_sat_user').find('input');
    //        var elements4 = $('#pnash_decap_user').find('input');


    //        elements1.prop('readonly', true);
    //        elements2.prop('readonly', true);
    //        elements3.prop('readonly', true);
    //        elements4.prop('readonly', false);

    //        // Enable only relevant image uploads
    //        document.getElementById('png_imgUpload_1').style.pointerEvents = 'auto';
    //        document.getElementById('png_imgUpload_2').style.pointerEvents = 'none';
    //        document.getElementById('png_imgUpload_3').style.pointerEvents = 'none';
    //        document.getElementById('png_imgUpload_4').style.pointerEvents = 'none';
    //        document.getElementById('png_imgUpload_5').style.pointerEvents = 'none';
    //        document.getElementById('png_imgUpload_6').style.pointerEvents = 'none';

    //        document.getElementById('png_imgUpload_28').style.pointerEvents = 'auto';
    //        document.getElementById('png_imgUpload_29').style.pointerEvents = 'auto';
    //    }


    //    else if (param_department === 'XSD') {
    //        isdisabled = "yes";
    //        $('#open_mdladdlot').addClass('disabled').prop('disabled', true);
    //        $('#open_deki').addClass('visually-hidden');
    //        $('#open_mdladdlot1').removeClass('visually-hidden');
    //        $('#open_status').removeClass('visually-hidden');
    //        $('#open_mdldone').removeClass('visually-hidden');
    //        $('#open_mdlshipping').removeClass('visually-hidden');

    //        $('#tab_deki').addClass('visually-hidden');
    //        $('#tab_addlot').removeClass('visually-hidden');

    //        loadRankOnce();

    //        //@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@-----------PNASHI NG
    //        var elements1 = $('#pnash_deki_user').find('input');
    //        var elements2 = $('#pnash_xray_user').find('input');
    //        var elements3 = $('#pnash_sat_user').find('input');
    //        var elements4 = $('#pnash_decap_user').find('input');

    //        elements1.prop('readonly', true);
    //        elements2.prop('readonly', false);
    //        elements3.prop('readonly', false);
    //        elements4.prop('readonly', false);

    //        document.getElementById('png_imgUpload_1').style.pointerEvents = 'none';
    //        document.getElementById('png_imgUpload_2').style.pointerEvents = 'auto';
    //        document.getElementById('png_imgUpload_3').style.pointerEvents = 'auto';
    //        document.getElementById('png_imgUpload_4').style.pointerEvents = 'auto';
    //        document.getElementById('png_imgUpload_5').style.pointerEvents = 'auto';
    //        document.getElementById('png_imgUpload_6').style.pointerEvents = 'auto';

    //        document.getElementById('png_imgUpload_28').style.pointerEvents = 'auto';
    //        document.getElementById('png_imgUpload_29').style.pointerEvents = 'auto';

    //    } else if (param_department === 'ALL') {
    //        isdisabled = "no";
    //        $('#open_mdladdlot').removeClass('disabled').prop('disabled', false);
    //        //@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@-----------PNASHI NG
    //        $('#open_deki').removeClass('visually-hidden');
    //        $('#open_mdladdlot1').removeClass('visually-hidden');
    //        $('#open_status').removeClass('visually-hidden');
    //        $('#open_mdldone').removeClass('visually-hidden');
    //        $('#open_mdlshipping').removeClass('visually-hidden');

    //        var elements1 = $('#pnash_deki_user').find('input');
    //        var elements2 = $('#pnash_xray_user').find('input');
    //        var elements3 = $('#pnash_sat_user').find('input');
    //        var elements4 = $('#pnash_decap_user').find('input');

    //        elements1.prop('readonly', false);
    //        elements2.prop('readonly', false);
    //        elements3.prop('readonly', false);
    //        elements4.prop('readonly', false);

    //        document.getElementById('png_imgUpload_1').style.pointerEvents = 'auto';
    //        document.getElementById('png_imgUpload_2').style.pointerEvents = 'auto';
    //        document.getElementById('png_imgUpload_3').style.pointerEvents = 'auto';
    //        document.getElementById('png_imgUpload_4').style.pointerEvents = 'auto';
    //        document.getElementById('png_imgUpload_5').style.pointerEvents = 'auto';
    //        document.getElementById('png_imgUpload_6').style.pointerEvents = 'auto';

    //        document.getElementById('png_imgUpload_28').style.pointerEvents = 'auto';
    //        document.getElementById('png_imgUpload_29').style.pointerEvents = 'auto';
    //        //@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@


    //    }
    //}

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
                url: "loadshipping.aspx/AddPrioLot",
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
                //console.log(response.success, response.username);

                if (response.success) {
                    //console.log('Received data:', response.fname);
                    //console.log('Received data:', response.lname);
                    fname = response.fname;
                    lname = response.lname;
                    empno = response.empno;
                    department = response.process;
                    //console.log(fname, lname, department);
                    $('#txt_empno').text(empno);
                    $('#txt_name').text(fname + ' ' + lname);
                    $('#user_avatar').text(                     // Added By 13999 To Show First And Last Name Initials
                        fname.charAt(0).toUpperCase() +
                        lname.charAt(0).toUpperCase()
                    );    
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


                console.log("Eto Add Lot" + response.d);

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

                    Swal.fire({
                        icon: "success",
                        title: "Successfully encoded!",
                        text: "Lot saved. You can encode the next lot.",
                        timer: 1800,
                        showConfirmButton: false
                    });
                    resetAddLotEncodingFields();

                    if ($.fn.DataTable.isDataTable('#mytbl4')) {
                        $('#mytbl4').DataTable().ajax.reload(null, false);
                    } else {
                        get_all_normal();
                    }
                }

            },
            error: function (xhr, status, error) {
                Swal.fire({
                    icon: "error",
                    title: "Encode failed",
                    text: xhr.responseText || error,
                });
            },
            complete: function () {
                unload_spinner();
            }
        });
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
    function loadFilters() {
        // Load Packages
        $.ajax({
            type: "POST",
            url: "loadalldata.aspx/GetPackages",
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                const packages = JSON.parse(response.d);
                $('#package-filter1').empty().append('<option value="">All Packages</option>');
                packages.forEach(pkg => {
                    $('#package-filter1').append(`<option value="${pkg}">${pkg}</option>`);
                });
            }
        });

        // Load Devices
        $.ajax({
            type: "POST",
            url: "loadalldata.aspx/GetDevices",
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                const devices = JSON.parse(response.d);
                $('#device-filter1').empty().append('<option value="">All Devices</option>');
                devices.forEach(device => {
                    $('#device-filter1').append(`<option value="${device}">${device}</option>`);
                });
            }
        });

        // Load Locations
        $.ajax({
            type: "POST",
            url: "loadalldata.aspx/GetLocations",
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                const locations = JSON.parse(response.d);
                $('#location-filter1').empty().append('<option value="">All Locations</option>');
                locations.forEach(location => {
                    $('#location-filter1').append($('<option>', { value: location, text: location }));
                });
            }
        });
        
    }
    // Added By 13999
    // Added Clear Filters For Easy UX With Login Verification
    $('#btnClearFilters').on('click', function () {
        if (!fname && !lname) {
            Swal.fire({
            icon: "info",
            title: "Uh-oh..",
            text: "You need to login first to access this!"
        });
            return;
        }
        // Reset dropdowns
        $('#package-filter1').val('');
        $('#device-filter1').val('');
        $('#location-filter1').val('');

        // Reset search box
        $('#txt_lotslipqr_search').val('');

        // Hide clear search icon
        $('#clear-search').hide();

        // Trigger change events if your table filters use them
        $('#package-filter1').trigger('change');
        $('#device-filter1').trigger('change');
        $('#location-filter1').trigger('change');
        $('#txt_lotslipqr_search').trigger('keyup');
    });


    function downloadNormalFilteredExcel() {
        //Added By 13999
        //Added Login Verification
        if (!fname && !lname) {
            Swal.fire({
            icon: "info",
            title: "Uh-oh..",
            text: "You need to login first to access this!"
        });
            return;
        }

        const lotType = $('#lottype-filter').val() || '';
        const package = $('#package-filter').val() || '';
        const device = $('#device-filter').val() || '';
        const qrSearch = $('#txt_lotslipqr_search1').val() || '';
        const startDate = $('#start-date').val() || '';
        const endDate = $('#end-date').val() || '';

        $.ajax({
            type: "POST",
            url: "loadalldata_normal.aspx/ExportToExcel",
            data: JSON.stringify({
                lotType: lotType,
                package: package,
                device: device,
                qrSearch: qrSearch,
                startDate: startDate,
                endDate: endDate
            }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                const filePath = response.d;
                if (filePath) {
                    window.location.href = filePath;
                } else {
                    Swal.fire({
                        icon: "warning",
                        title: "Export Failed",
                        text: "No file was generated."
                    });
                }
            },
            error: function (xhr, status, error) {
                Swal.fire({
                    icon: "error",
                    title: "Export Error",
                    text: xhr.responseText || error
                });
            }
        });
    }


    // Updated By 13999
    // Added SweetAlert Date Range Selection For Excel Export
    async function downloadFilteredExcel() {

        // Added By 13999
        // Verify user is logged in before allowing export
        if (!fname && !lname) {
            Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!"
            });
            return;
        }

        // Existing filter values from QAT page
        // Updated By 13999: Included in export filtering
        const pkg = $('#package-filter1').val();
        const device = $('#device-filter1').val();
        const location = $('#location-filter1').val();

        // Updated By 13999
        // Prompt user to select a date range before exporting
        // This prevents exporting the entire MRACS_Data table,
        // which may cause SQL timeout due to excessive records
        const { value: dates } = await Swal.fire({
            title: 'Select Export Date Range',
            html: `
                <div style="
                    display:flex;
                    flex-direction:column;
                    align-items:flex-start;
                    gap:8px;
                    width:100%;
                ">
                    <label for="swal-start-date">
                        Start Date
                    </label>

                    <input
                        id="swal-start-date"
                        type="date"
                        class="swal2-input"
                        style="margin:0;width:100%;"
                    />

                    <label for="swal-end-date">
                        End Date
                    </label>

                    <input
                        id="swal-end-date"
                        type="date"
                        class="swal2-input"
                        style="margin:0;width:100%;"
                    />
                </div>
            `,
            focusConfirm: false,
            showCancelButton: true,
            confirmButtonText: 'Export',
            preConfirm: () => {
                const startDate = document.getElementById('swal-start-date').value;
                const endDate = document.getElementById('swal-end-date').value;

                if (!startDate || !endDate) {
                    Swal.showValidationMessage(
                        'Please select Start Date and End Date'
                    );
                    return false;
                }

                return { startDate, endDate };
            }
        });

        // Updated By 13999
        // User clicked Cancel
        if (!dates)
            return;

        // Updated By 13999
        // Display loading indicator while generating export file
        Swal.fire({
            title: 'Generating Export...',
            allowOutsideClick: false,
            allowEscapeKey: false,
            showConfirmButton: false,
            didOpen: () => {
                Swal.showLoading();
            }
        });

        $.ajax({

            type: "POST",

            // Updated By 13999
            // Call server-side export method
            url: "loadalldata.aspx/ExportFilteredToExcel",

            // Updated By 13999
            // Send page filters and user-selected date range
            data: JSON.stringify({
                pkgFilter: pkg,
                deviceFilter: device,
                locationFilter: location,
                startDate: dates.startDate,
                endDate: dates.endDate
            }),

            contentType: "application/json; charset=utf-8",
            dataType: "json",

            success: function (response) {

                // Updated By 13999
                // Close loading dialog
                Swal.close();

                // Updated By 13999
                // Export successfully generated
                const fileUrl = response.d;

                Swal.fire({
                    icon: "success",
                    title: "Export Complete",
                    text: "Your file is ready."
                });

                // Updated By 13999
                // Download file without opening a new browser tab
                window.location.href = fileUrl;
            },

            error: function (xhr, status, error) {

                // Updated By 13999
                // Close loading dialog before displaying error
                Swal.close();

                // Updated By 13999
                // Display server-side export errors
                Swal.fire({
                    icon: "error",
                    title: "Download Failed",
                    text: xhr.responseText || error
                });
            }
        });
    }

    // Export all matching QAT WIP and Done Lots, not just the current table page.
    async function downloadQatFilteredExcel() {
        if (!fname && !lname) {
            Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!"
            });
            return;
        }

        const location = getFloorFilter('#qat-floor-filter');
        const { value: dates } = await Swal.fire({
            title: 'Select Export Date Range',
            html: `
                <div style="display:flex;flex-direction:column;align-items:flex-start;gap:8px;width:100%;">
                    <label for="qat-export-start-date">Start Date</label>
                    <input id="qat-export-start-date" type="date" class="swal2-input" style="margin:0;width:100%;" />
                    <label for="qat-export-end-date">End Date</label>
                    <input id="qat-export-end-date" type="date" class="swal2-input" style="margin:0;width:100%;" />
                    <small>Dates refer to the lot's latest recorded update, not individual XSD encoding events.</small>
                </div>`,
            focusConfirm: false,
            showCancelButton: true,
            confirmButtonText: 'Export',
            preConfirm: () => {
                const startDate = document.getElementById('qat-export-start-date').value;
                const endDate = document.getElementById('qat-export-end-date').value;
                if (!startDate || !endDate || startDate > endDate) {
                    Swal.showValidationMessage('Please select a valid Start Date and End Date.');
                    return false;
                }
                return { startDate, endDate };
            }
        });

        if (!dates)
            return;

        Swal.fire({
            title: 'Generating Export...',
            allowOutsideClick: false,
            allowEscapeKey: false,
            showConfirmButton: false,
            didOpen: () => Swal.showLoading()
        });

        $.ajax({
            type: "POST",
            url: "load_lotstatus.aspx/ExportQatToExcel",
            data: JSON.stringify({
                locationFilter: location,
                startDate: dates.startDate,
                endDate: dates.endDate
            }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                Swal.close();
                Swal.fire({
                    icon: "success",
                    title: "Export Complete",
                    text: "Your file is ready."
                });
                window.location.href = response.d;
            },
            error: function (xhr, status, error) {
                Swal.close();
                Swal.fire({
                    icon: "error",
                    title: "Download Failed",
                    text: xhr.responseJSON?.Message || error || "Unable to generate the report."
                });
            }
        });
    }

    function get_all() {
        load_spinner();

        if ($.fn.DataTable.isDataTable('#mytbl')) {
            $('#mytbl').DataTable().destroy();
        }
        // adjust1 table (ok)
        const table = $('#mytbl').DataTable({
            serverSide: true,
            processing: true,
            pagingType: 'simple_numbers',
            deferRender: true,
            pageLength: 10,
            lengthMenu: [[10, 50, 100], [10, 50, 100]],
            order: [[5, 'desc']],
            ajax: {
                url: 'loadalldata.aspx/GetData',
                type: 'POST',
                contentType: 'application/json; charset=utf-8',
                dataType: 'json',
                data: function (d) {
                    return JSON.stringify({
                        start: d.start,
                        length: d.length,
                        search: d.search.value,
                        pkgFilter: $('#package-filter1').val(),
                        deviceFilter: $('#device-filter1').val(),
                        locationFilter: $('#location-filter1').val()
                    });
                },
                dataSrc: function (json) {
                    console.log("Full response from server:", json);

                    if (json?.d) {
                        json.recordsTotal = json.d.recordsTotal;
                        json.recordsFiltered = json.d.recordsFiltered;

                        const data = json.d.data;

                        if (Array.isArray(data)) {
                            return data;
                        } else {
                            console.warn("Data array not found in server response.");
                            return [];
                        }
                    } else {
                        console.warn("Invalid response format.");
                        return [];
                    }
                },
                error: function (xhr, status, error) {
                    console.error('Error fetching data:', error);
                    Swal.fire({
                        icon: "error",
                        title: "Error Occurred!",
                        text: xhr.responseText || error,
                    });
                    unload_spinner();
                }
            },

            columns: [
                //{ title: "QAT Status", data: "status" },
                { title: "Keep Sample", data: "keepsample" },
                { title: "Lot Number", data: "lotnumber" },
                { title: "Lot Type", data: "lot_type" },
                { title: "Package", data: "pkg" },
                { title: "Device", data: "device" },
                { title: "Location", data: "deki_location" },
                { title: "Created By", data: "proceedby" },
                { title: "Date Added", data: "dateadded" },
                { title: "Date Updated", data: "dateupdated" },
                {
                    title: "QAT",
                    data: function (row) {
                        return row.lotnumber + " " + row.keepsample;
                    },
                    render: function (data, type, row) {
                        return `
        <div class="dropdown">
            <button class="btn dropdown-toggle" style="color:white;background-color:#26648E"
                onclick="load_lot_status('${row.lotnumber}', '${row.keepsample}')"
                type="button" data-bs-toggle="dropdown" aria-expanded="false">
                <i class="fa fa-pen-to-square"></i>
            </button>
            <ul class="dropdown-menu">
                <li><button class="dropdown-item my-btn-1" onclick="get_pnashi_data('${row.lotnumber}', 'PNASHI NG')">Edit Pnashi NG</button></li>
                <li><button class="dropdown-item my-btn-2" onclick="get_ong_data('${row.lotnumber}', 'OS NG')">Edit OS NG</button></li>
                <li><button class="dropdown-item my-btn-3" onclick="get_ft_a1_data('${row.lotnumber}', 'FT A1')">Edit FT A1 NG</button></li>
                <li><button class="dropdown-item my-btn-4" onclick="get_ft_a2_data('${row.lotnumber}', 'FT A2')">Edit FT A2 NG</button></li>
                <li><button class="dropdown-item my-btn-5" onclick="get_ft_a3_data('${row.lotnumber}', 'FT A3')">Edit FT A3 NG</button></li>
                <li><button class="dropdown-item my-btn-6" onclick="get_ft_a4_data('${row.lotnumber}', 'FT A4')">Edit FT A4 NG</button></li>
                <li><button class="dropdown-item my-btn-7" onclick="get_ft_a5_data('${row.lotnumber}', 'FT A5')">Edit FT A5 NG</button></li>
                <li><button class="dropdown-item my-btn-8" onclick="get_tp1_data('${row.lotnumber}', 'TP NG')">Edit TP NG DEKI</button></li>
                <li><button class="dropdown-item my-btn-9" onclick="get_tp_data('${row.lotnumber}', 'TP NG')">Edit TP NG with QAT</button></li>
                <li><button class="dropdown-item my-btn-10" onclick="get_tpm_data('${row.lotnumber}', 'MECHA TP')">Edit TP MECHA</button></li>
            </ul>
        </div>`;
                    }
                },
                {
                    title: "PREVIEW",
                    data: function (row) {
                        return row.lotnumber + " " + row.keepsample;
                    },
                    render: function (data, type, row) {
                        return `
        <div class="dropdown">
            <button class="btn dropdown-toggle" style="color:white;background-color:#26648E"
                onclick="load_lot_status('${row.lotnumber}', '${row.keepsample}')"
                type="button" data-bs-toggle="dropdown" aria-expanded="false">
                <i class="fa fa-file-pdf"></i>
            </button>
            <ul class="dropdown-menu">
                <li><a class="dropdown-item my-btn-1" onclick="view_pnashi_data('${row.lotnumber}', 'PNASHI NG', 'pnashi')">View Pnashi NG</a></li>
                <li><a class="dropdown-item my-btn-2" onclick="view_pnashi_data('${row.lotnumber}', 'OS NG', 'osng')">View OS NG</a></li>
                <li><a class="dropdown-item my-btn-3" onclick="view_pnashi_data('${row.lotnumber}', 'FT A1', 'fta1')">View FT A1 NG</a></li>
                <li><a class="dropdown-item my-btn-4" onclick="view_pnashi_data('${row.lotnumber}', 'FT A2', 'fta2')">View FT A2 NG</a></li>
                <li><a class="dropdown-item my-btn-5" onclick="view_pnashi_data('${row.lotnumber}', 'FT A3', 'fta3')">View FT A3 NG</a></li>
                <li><a class="dropdown-item my-btn-6" onclick="view_pnashi_data('${row.lotnumber}', 'FT A4', 'fta4')">View FT A4 NG</a></li>
                <li><a class="dropdown-item my-btn-7" onclick="view_pnashi_data('${row.lotnumber}', 'FT A5', 'fta5')">View FT A5 NG</a></li>
                <li><a class="dropdown-item my-btn-8">View TP NG DEKI</a></li>
                <li><a class="dropdown-item my-btn-9">View TP NG with QAT</a></li>
                <li><a class="dropdown-item my-btn-10">View TP MECHA</a></li>
            </ul>
        </div>`;
                    }
                }
            ],
            createdRow: function (row, data) {
                const statusText = data.status;
                if (colorMapping.hasOwnProperty(statusText)) {
                    const cell = $('td', row).eq(0);
                    const color = colorMapping[statusText];
                    const span = $('<span>').text(statusText).css({
                        display: 'inline-block',
                        padding: '5px 10px',
                        borderRadius: '20px',
                        backgroundColor: color,
                        color: 'white',
                        fontWeight: 'bold',
                        whiteSpace: 'nowrap',
                        width: '100%',
                        textAlign: 'center',
                    });
                    cell.empty().append(span);
                }
            }
            //drawCallback: function () {
            //    unload_spinner();
            //}
        });
        unload_spinner();
        $('#package-filter1, #device-filter1, #location-filter1').on('change keyup', function () {
            table.ajax.reload();
        });
    }

    var table;
    function loadDevicesDropdown() {
        $.ajax({
            url: 'loadalldata_normal.aspx/GetDevices',
            type: 'POST',
            contentType: 'application/json; charset=utf-8',
            dataType: 'json',
            success: function (response) {
                const devices = JSON.parse(response.d);
                const $dropdown = $('#device-filter');
                $dropdown.empty().append('<option value="">All Devices</option>');

                devices.forEach(device => {
                    if (device) {
                        $dropdown.append(`<option value="${device}">${device}</option>`);
                    }
                });
            },
            error: function (xhr, status, error) {
                console.error("Failed to load packages:", error);
            }
        });
        $.ajax({
            url: 'loadalldata_normal.aspx/GetPackages',
            type: 'POST',
            contentType: 'application/json; charset=utf-8',
            dataType: 'json',
            success: function (response) {
                const packages = JSON.parse(response.d);
                const $dropdown = $('#package-filter');
                $dropdown.empty().append('<option value="">All Packages</option>');

                packages.forEach(pkg => {
                    if (pkg) {
                        $dropdown.append(`<option value="${pkg}">${pkg}</option>`);
                    }
                });
            },
            error: function (xhr, status, error) {
                console.error("Failed to load packages:", error);
            }
        });
    }

    function get_all_normal() {
        load_spinner();



        if ($.fn.DataTable.isDataTable('#mytbl4')) {
            const existing = $('#mytbl4').DataTable();
            existing.clear();
            existing.destroy();
            $('#mytbl4').empty();
        }


        const table = $('#mytbl4').DataTable({
            serverSide: true,
            processing: true,
            scrollX: true,
            scrollCollapse: true,
            autoWidth: false,
            pagingType: 'simple_numbers',
            ajax: {
                url: 'loadalldata_normal.aspx/GetData',
                type: 'POST',
                contentType: 'application/json; charset=utf-8',
                dataType: 'json',
                data: function (d) {
                    const payload = {
                        start: d.start,
                        length: d.length,
                        search: d.search.value,
                        lotType: $('#lottype-filter').val(),
                        package: $('#package-filter').val(),
                        device: $('#device-filter').val(),
                        qrSearch: $('#txt_lotslipqr_search1').val(),
                        startDate: $('#start-date').val(),
                        endDate: $('#end-date').val()
                    };
                    console.log("Sending filters:", payload);
                    return JSON.stringify(payload);
                },
                dataSrc: function (json) {

                    console.log("Raw response from server:", json);

                    if (json?.d) {
                        let parsed;
                        try {
                            parsed = JSON.parse(json.d);
                        } catch (e) {
                            console.error("Failed to parse json.d:", e);
                            return [];
                        }

                        // Log parsed data for debugging
                        console.log("Parsed data:", parsed);

                        // Set total records for DataTables
                        json.recordsTotal = parsed.recordsTotal;
                        json.recordsFiltered = parsed.recordsFiltered;

                        return parsed.data || [];
                    } else {
                        console.warn("Invalid response format.");
                        return [];
                    }

                },
                error: function (xhr, status, error) {
                    console.error('Error fetching data:', error);
                    Swal.fire({
                        icon: "error",
                        title: "Error Occurred!",
                        text: xhr.responseText || error,
                    });
                    unload_spinner();
                }
            },
            columns: [
                { title: "Keep Sampling", data: "deki_keepsampling", render: data => data?.toUpperCase() || '' },
                { title: "Lot Number", data: "lotnumber", render: data => data?.toUpperCase() || '' },
                { title: "Lot Type", data: "lot_type", render: data => data?.toUpperCase() || '' },
                { title: "Package", data: "pkg", render: data => data?.toUpperCase() || '' },
                { title: "Device", data: "device", render: data => data?.toUpperCase() || '' },
                { title: "Created By", data: "proceedby", render: data => data?.toUpperCase() || '' },
                { title: "With Feedback?", data: "withfeedback", render: data => data?.toUpperCase() || '' },
                { title: "Ks Qty", data: "qty" },
                { title: "Pn/N", data: null, render: (data, type, row) => `${row.pn || ''}/${row.n || ''}` },
                { title: "Remarks", data: "remarks", render: data => data?.toUpperCase() || '' },
                { title: "Date Added", data: "dateadded" },
                { title: "Location", data: "dateupdated", render: data => data?.toUpperCase() || '' },
                {
                    title: "DEKI",
                    data: null,
                    render: (data, type, row) => {
                        return `<button class="btn edit-btn-deki" style="color:white;background-color:#26648E"
                    onclick="get_deki_data('${row.lotnumber}', '${row.deki_keepsampling}')" type="button">
                    <i class="fa fa-pen-to-square"></i></button>`;
                    }
                }
            ],
            createdRow: function (row, data, dataIndex) {
                const statusText = data.deki_keepsampling;
                if (colorMapping.hasOwnProperty(statusText)) {
                    const cell = $('td', row).eq(0);
                    const color = colorMapping[statusText];
                    const span = $('<span>').text(statusText).css({
                        display: 'inline-block',
                        padding: '5px 10px',
                        borderRadius: '20px',
                        backgroundColor: color,
                        color: 'white',
                        fontWeight: 'bold',
                        whiteSpace: 'nowrap',
                        width: '100%',
                        textAlign: 'center'
                    });
                    cell.empty().append(span);
                }

                const cleaned_devices = special_devices.map(item => item.device.replace(/\s+/g, ''));
                const devicetext = data.device.replace(/\s+/g, '');
                if (cleaned_devices.includes(devicetext)) {
                    const cell = $('td', row).eq(4);
                    const span = $('<span>').text(devicetext).css({
                        display: 'inline-block',
                        padding: '5px 10px',
                        borderRadius: '20px',
                        backgroundColor: 'blue',
                        color: 'white',
                        fontWeight: 'bold',
                        whiteSpace: 'nowrap',
                        width: '100%',
                        textAlign: 'center'
                    }).addClass('blinking');
                    cell.empty().append(span);
                }

                if (isdisabled === "yes") {
                    const cell = $('td', row).eq(12);
                    const button = cell.find('.edit-btn-deki');
                    button.addClass('disabled').prop('disabled', true);
                }
            },
            drawCallback: function () {
                table.columns.adjust();
                resizeChart('main1');
                unload_spinner();
            }
        });

        $('#lottype-filter, #package-filter, #device-filter, #txt_lotslipqr_search1, #start-date, #end-date')
            .on('change keyup', function () {
                table.page(0).draw('page');
            })
            .on('keypress', function (e) {
                if (e.which === 13) {
                    e.preventDefault();
                }
            });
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
        // reset
        if ($.fn.DataTable.isDataTable('#mytbl1')) {
            $('#mytbl1').DataTable().destroy();
            $('#mytbl1').empty();
        }

        $('#mytbl1').DataTable({
            serverSide: true,
            processing: true,
            pagingType: 'simple_numbers',
            pageLength: 10, //Revised by 13999
            lengthMenu: [[10, 50, 100], [10, 50, 100]], //Revised by 13999
            scrollX: true,
            order: [[5, 'desc']],

            ajax: {
                url: 'load_lotstatus.aspx/GetDataLazy',
                type: 'POST',
                contentType: 'application/json; charset=utf-8',
                dataType: 'json',

                // DataTables provides "d" here
                data: function (d) {
                    return JSON.stringify({
                        draw: d.draw,
                        start: d.start,
                        length: d.length,
                        search: d.search.value || '',
                        deviceFilter: $('#deviceFilter').val() || '',
                        locationFilter: getFloorFilter('#qat-floor-filter')
                    });
                },

                // unwrap ASP.NET "d"
                dataFilter: function (data) {
                    var json = JSON.parse(data);
                    return JSON.stringify(json.d); 
                },

                error: function (xhr) {
                    console.error('❌ AJAX Error:', xhr.responseText);
                }
            },

            columns: [
                {
                    title: "Status",
                    data: "status",
                    render: function (data) { return (data || '').toUpperCase(); }
                },
                {
                    title: "Lotnumber",
                    data: "lotnumber",
                    render: function (data) { return (data || '').toUpperCase(); }
                },
                {
                    title: "Device",
                    data: "device",
                    render: function (data) { return (data || '').toUpperCase(); }
                },
                {
                    title: "Location",
                    data: "deki_location",
                    render: function (data) { return (data || '').toUpperCase(); }
                },
                { title: "Lot Type", data: "lot_type" },
                {
                    title: "DateAdded",
                    data: "dateadded",
                    render: function (data) {
                        if (!data) return '';
                        try { return new Date(data).toLocaleString(); } catch { return data; }
                    }
                },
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
                    title: "PREVIEW",
                    data: null,
                    render: function (data, type, row) {
                        return '<div class="dropdown">' +
                            '<button class="btn dropdown-toggle" style="color:white;background-color:#26648E" ' +
                            'onclick="load_lot_status(\'' + (row.lotnumber || '') + '\', \'' + (row.keepsample || '') + '\')" ' +
                            'type="button" data-bs-toggle="dropdown" aria-expanded="false"><i class="fa fa-file-pdf"></i></button>' +
                            '<ul class="dropdown-menu">' +
                            '<li><a class="dropdown-item my-btn-1" onclick="view_pnashi_data(\'' + (row.lotnumber || '') + '\', \'' + (row.keepsample || '') + '\',\'pnashi\')">View Pnashi NG</a></li>' +
                            '<li><a class="dropdown-item my-btn-2" onclick="view_pnashi_data(\'' + (row.lotnumber || '') + '\', \'' + (row.keepsample || '') + '\',\'osng\')">View OS NG</a></li>' +
                            '<li><a class="dropdown-item my-btn-3" onclick="view_pnashi_data(\'' + (row.lotnumber || '') + '\', \'' + (row.keepsample || '') + '\',\'fta1\')">View FT A1 NG</a></li>' +
                            '<li><a class="dropdown-item my-btn-4" onclick="view_pnashi_data(\'' + (row.lotnumber || '') + '\', \'' + (row.keepsample || '') + '\',\'fta2\')">View FT A2 NG</a></li>' +
                            '<li><a class="dropdown-item my-btn-5" onclick="view_pnashi_data(\'' + (row.lotnumber || '') + '\', \'' + (row.keepsample || '') + '\',\'fta3\')">View FT A3 NG</a></li>' +
                            '<li><a class="dropdown-item my-btn-6" onclick="view_pnashi_data(\'' + (row.lotnumber || '') + '\', \'' + (row.keepsample || '') + '\',\'fta4\')">View FT A4 NG</a></li>' +
                            '<li><a class="dropdown-item my-btn-7" onclick="view_pnashi_data(\'' + (row.lotnumber || '') + '\', \'' + (row.keepsample || '') + '\',\'fta5\')">View FT A5 NG</a></li>' +
                            '<li><a class="dropdown-item my-btn-8">View TP NG DEKI</a></li>' +
                            '<li><a class="dropdown-item my-btn-9">View TP NG with QAT</a></li>' +
                            '<li><a class="dropdown-item my-btn-10">View TP MECHA</a></li>' +
                            '</ul>' +
                            '</div>';
                    }
                }
            ],

            createdRow: function (row, data) {
                // === Status styling ===
                var statusText = data.status;
                if (typeof colorMapping !== 'undefined' && colorMapping.hasOwnProperty(statusText)) {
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

                // === Device styling ===
                var cleaned_devices = (window.special_devices || []).map(function (item) {
                    return (item.device || '').replace(/\s+/g, '');
                });
                var devicetext = (data.device || '').replace(/\s+/g, '');
                if (cleaned_devices.includes(devicetext)) {
                    var cell2 = $('td', row).eq(2);
                    var span2 = $('<span>').text(devicetext).css({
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
                    cell2.empty().append(span2);
                }

                // === Icon replacements ===
                $('td', row).each(function () {
                    var cellValue = $(this).text().trim();
                    if (cellValue === 'N/A')
                        $(this).html('<i class="fa fa-minus" style="color:black; font-size: 200%"></i>');
                    if (cellValue === 'DONE-GREEN')
                        $(this).html('<i class="fa-solid fa-circle" style="color:darkgreen; font-size: 200%"></i>');
                    if (cellValue === 'DONE-RED')
                        $(this).html('<i class="fa-solid fa-circle" style="color:crimson; font-size: 200%"></i>');
                    if (cellValue === 'PENDING')
                        $(this).html('<i class="fa-solid fa-circle-half-stroke" style="color:rgb(237, 120, 6); font-size: 200%"></i>');
                });
            }
        });

        $('#qat-floor-filter').off('change.qatFloor').on('change.qatFloor', function () {
            $('#mytbl1').DataTable().page(0).draw('page');
        });
    }

    function get_lot_status_DONE() {
        /* load_spinner();*/

        // If already initialized, just reload the current page
        if ($.fn.DataTable.isDataTable('#mytbl2')) {
            $('#mytbl2').DataTable().ajax.reload(null, false);
            return;
        }

        $('#mytbl2').DataTable({
            destroy: true,                 // safe re-init
            serverSide: true,              // true lazy load
            processing: true,              // DataTables processing indicator
            deferRender: true,             // faster DOM handling
            scrollX: true,
            pageLength: 10,
            lengthMenu: [[10, 50, 100], [10, 50, 100]], // Revised by 13999
            order: [[5, 'desc']],          // DateAdded is the 6th column (0-based index 5)
            ajax: {
                url: 'loadalldata_done.aspx/GetDone',   // ASP.NET WebMethod endpoint
                type: 'POST',
                contentType: 'application/json; charset=utf-8',
                dataType: 'json',
                data: function (d) {
                    // Map DataTables request to your WebMethod parameters
                    return JSON.stringify({
                        start: d.start,
                        length: d.length,
                        search: d.search?.value || '',
                        deviceFilter: $('#device-filter').val() || '',
                        pkgFilter: $('#package-filter').val() || '',
                        locationFilter: getFloorFilter('#done-floor-filter'),
                        startDate: $('#start-date').val() || '',
                        endDate: $('#end-date').val() || ''
                    });
                },
                dataSrc: function (json) {
                    // ASP.NET WebMethods often wrap payload in json.d (string or object)
                    const payload = json?.d
                        ? (typeof json.d === 'string' ? JSON.parse(json.d) : json.d)
                        : json;

                    if (!payload) {
                        console.warn('Unexpected server payload:', json);
                        return [];
                    }

                    // Ensure DataTables sees totals on the response (it reads them off the top-level object)
                    json.recordsTotal = payload.recordsTotal ?? 0;
                    json.recordsFiltered = payload.recordsFiltered ?? payload.recordsTotal ?? 0;

                    // Return only the array of rows
                    return payload.data || [];
                },
                error: function (xhr, status, error) {
                    console.error('DONE table load error:', error, xhr?.responseText);
                    Swal.fire({
                        icon: 'error',
                        title: 'Error Occurred!',
                        text: xhr?.responseText || error
                    });
                }
            },
            columns: [
                {
                    title: "Status",
                    data: "status",
                    render: (d) => (d || '').toUpperCase()
                },
                {
                    title: "Lotnumber",
                    data: "lotnumber",
                    render: (d) => (d || '').toUpperCase()
                },
                {
                    title: "Device",
                    data: "device",
                    render: (d) => (d || '').toUpperCase()
                },
                {
                    title: "Location",
                    data: "deki_location",
                    render: (d) => (d || '').toUpperCase()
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
                    data: null,
                    orderable: false,
                    searchable: false,
                    render: (data, type, row) => {
                        const lot = (row.lotnumber || '').replace(/'/g, "\\'");
                        const keep = (row.keepsample || '').replace(/'/g, "\\'");
                        const status = (row.status || '').replace(/'/g, "\\'");
                        return (
                        '<button type="button" class="btn" id="btn_edit_qty" ' +
                        'style="color:white;background-color:#26648E;white-space:nowrap" ' +
                        `onclick="edit_qty_form('${lot}', '${keep}', '${status}')">` +
                        '<i class="fa-regular fa-square-plus"></i></button>'
                        );
                    }
                },
                {
                    title: "PREVIEW",
                    data: null,
                    orderable: false,
                    searchable: false,
                    render: (data, type, row) => {
                        const lot = (row.lotnumber || '').replace(/'/g, "\\'");
                        const keep = (row.keepsample || '').replace(/'/g, "\\'");
                        return '<div class="dropdown">' +
                            `<button class="btn dropdown-toggle" style="color:white;background-color:#26648E" ` +
                            `onclick="load_lot_status('${lot}', '${keep}')" type="button" data-bs-toggle="dropdown" aria-expanded="false">` +
                            '<i class="fa fa-file-pdf"></i></button>' +
                            '<ul class="dropdown-menu">' +
                            `<li><a class="dropdown-item my-btn-1" onclick="view_pnashi_data('${lot}', '${keep}','pnashi')">View Pnashi NG</a></li>` +
                            `<li><a class="dropdown-item my-btn-2" onclick="view_pnashi_data('${lot}', '${keep}','osng')">View OS NG</a></li>` +
                            `<li><a class="dropdown-item my-btn-3" onclick="view_pnashi_data('${lot}', '${keep}','fta1')">View FT A1 NG</a></li>` +
                            `<li><a class="dropdown-item my-btn-4" onclick="view_pnashi_data('${lot}', '${keep}','fta2')">View FT A2 NG</a></li>` +
                            `<li><a class="dropdown-item my-btn-5" onclick="view_pnashi_data('${lot}', '${keep}','fta3')">View FT A3 NG</a></li>` +
                            `<li><a class="dropdown-item my-btn-6" onclick="view_pnashi_data('${lot}', '${keep}','fta4')">View FT A4 NG</a></li>` +
                            `<li><a class="dropdown-item my-btn-7" onclick="view_pnashi_data('${lot}', '${keep}','fta5')">View FT A5 NG</a></li>` +
                            '<li><a class="dropdown-item my-btn-8">View TP NG DEKI</a></li>' +
                            '<li><a class="dropdown-item my-btn-9">View TP NG with QAT</a></li>' +
                            '<li><a class="dropdown-item my-btn-10">View TP MECHA</a></li>' +
                            '</ul></div>';
                    }
                }
            ],
            createdRow: function (row, data) {
                // Status pill
                const statusText = data?.status || '';
                if (typeof colorMapping === 'object' && colorMapping.hasOwnProperty(statusText)) {
                    const cell = $('td', row).eq(0);
                    const color = colorMapping[statusText];
                    const span = $('<span>').text(statusText).css({
                        display: 'inline-block',
                        padding: '5px 10px',
                        borderRadius: '20px',
                        backgroundColor: color,
                        color: 'white',
                        fontWeight: 'bold',
                        whiteSpace: 'nowrap',
                        width: '100%',
                        textAlign: 'center'
                    });
                    cell.empty().append(span);
                }

                // Highlight special devices
                const cleanedDevices = Array.isArray(special_devices)
                    ? special_devices.map(it => (it.device || '').replace(/\s+/g, ''))
                    : [];
                const devicetext = (data.device || '').replace(/\s+/g, '');
                if (cleanedDevices.includes(devicetext)) {
                    const cell = $('td', row).eq(2);
                    const span = $('<span>').text(devicetext).css({
                        display: 'inline-block',
                        padding: '5px 10px',
                        borderRadius: '20px',
                        backgroundColor: 'blue',
                        color: 'white',
                        fontWeight: 'bold',
                        whiteSpace: 'nowrap',
                        width: '100%',
                        textAlign: 'center'
                    }).addClass('blinking');
                    cell.empty().append(span);
                }

                // Icon substitutions
                $('td', row).each(function () {
                    const val = ($(this).text() || '').trim();
                    if (val === 'N/A') {
                        $(this).html('<i class="fa fa-minus" style="color:black; font-size: 200%"></i>');
                    } else if (val === 'DONE-GREEN') {
                        $(this).html('<i class="fa-solid fa-circle" style="color:darkgreen; font-size: 200%"></i>');
                    } else if (val === 'DONE-RED') {
                        $(this).html('<i class="fa-solid fa-circle" style="color:crimson; font-size: 200%"></i>');
                    } else if (val === 'PENDING') {
                        $(this).html('<i class="fa-solid fa-circle-half-stroke" style="color:rgb(237, 120, 6); font-size: 200%"></i>');
                    }
                });
            },
            drawCallback: function () {
                // Adjust column widths after the table is visible
                const inst = $('#mytbl2').DataTable();
                inst.columns.adjust();
                unload_spinner();
            }
        });

        $('#done-floor-filter').off('change.doneFloor').on('change.doneFloor', function () {
            $('#mytbl2').DataTable().page(0).draw('page');
        });
    }
    function get_shipping_status() {
        /*  load_spinner();*/

        // Destroy existing instance (or use destroy: true in init)
        if ($.fn.DataTable.isDataTable('#mytbl3')) {
            $('#mytbl3').DataTable().destroy();
            $('#mytbl3').empty();
        }

        const table = $('#mytbl3').DataTable({
            destroy: true,                 // safe re-init
            serverSide: true,              // true lazy load
            processing: true,              // DataTables processing indicator
            deferRender: true,             // faster DOM handling
            scrollX: true,
            pageLength: 10,
            lengthMenu: [[10, 50, 100], [10, 50, 100]], // Revised by 13999
            order: [[4, 'desc']],          // DateAdded is the 5th column (index 4)
            ajax: {
                url: 'loadshipping.aspx/GetShipping',   // PageMethod endpoint
                type: 'POST',
                contentType: 'application/json; charset=utf-8',
                dataType: 'json',
                data: function (d) {
                    // Map DataTables request to your method params
                    const payload = {
                        start: d.start,
                        length: d.length,
                        search: d.search?.value || '',
                        // add optional filters here if you have UI inputs:
                        deviceFilter: $('#device-filter').val() || '',
                        pkgFilter: $('#package-filter').val() || '',
                        locationFilter: getFloorFilter('#shipping-floor-filter'),
                        startDate: $('#start-date').val() || '',
                        endDate: $('#end-date').val() || ''
                    };
                    return JSON.stringify(payload);
                },
                dataSrc: function (json) {
                    // For ASP.NET PageMethods, sometimes the payload is in json.d.
                    // json.d may be a stringified JSON or an object.
                    const payload = json?.d
                        ? (typeof json.d === 'string' ? JSON.parse(json.d) : json.d)
                        : json;

                    if (!payload || !Array.isArray(payload.data)) {
                        console.warn('Unexpected server payload:', json);
                        return [];
                    }

                    // Ensure DataTables sees totals at the top level (when it expects them)
                    json.recordsTotal = payload.recordsTotal ?? 0;
                    json.recordsFiltered = payload.recordsFiltered ?? payload.recordsTotal ?? 0;

                    return payload.data;
                },
                error: function (xhr, status, error) {
                    console.error('Error fetching data:', error, xhr?.responseText);
                    Swal.fire({
                        icon: "error",
                        title: "Error Occurred!",
                        text: xhr?.responseText || error,
                    });
                }
            },
            columns: [
                { title: "Status", data: "status" },
                {
                    title: "Lotnumber",
                    data: "lotnumber",
                    render: (d) => (d || '').toUpperCase()
                },
                {
                    title: "Device",
                    data: "device",
                    render: (d) => (d || '').toUpperCase()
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
                    title: "PREVIEW",
                    data: null,
                    orderable: false,
                    searchable: false,
                    render: function (data, type, row) {
                        const lot = (row.lotnumber || '').replace(/'/g, "\\'");
                        const keep = (row.keepsample || '').replace(/'/g, "\\'");
                        return '<div class="dropdown">'
                            + '<button class="btn dropdown-toggle" style="color:white;background-color:#26648E" '
                            + `onclick="load_lot_status('${lot}', '${keep}')" type="button" data-bs-toggle="dropdown" aria-expanded="false">`
                            + '<i class="fa fa-file-pdf"></i></button>'
                            + '<ul class="dropdown-menu">'
                            + `<li><a class="dropdown-item my-btn-1" onclick="view_pnashi_data('${lot}', '${keep}','pnashi')">View Pnashi NG</a></li>`
                            + `<li><a class="dropdown-item my-btn-2" onclick="view_pnashi_data('${lot}', '${keep}','osng')">View OS NG</a></li>`
                            + `<li><a class="dropdown-item my-btn-3" onclick="view_pnashi_data('${lot}', '${keep}','fta1')">View FT A1 NG</a></li>`
                            + `<li><a class="dropdown-item my-btn-4" onclick="view_pnashi_data('${lot}', '${keep}','fta2')">View FT A2 NG</a></li>`
                            + `<li><a class="dropdown-item my-btn-5" onclick="view_pnashi_data('${lot}', '${keep}','fta3')">View FT A3 NG</a></li>`
                            + `<li><a class="dropdown-item my-btn-6" onclick="view_pnashi_data('${lot}', '${keep}','fta4')">View FT A4 NG</a></li>`
                            + `<li><a class="dropdown-item my-btn-7" onclick="view_pnashi_data('${lot}', '${keep}','fta5')">View FT A5 NG</a></li>`
                            + '<li><a class="dropdown-item my-btn-8">View TP NG DEKI</a></li>'
                            + '<li><a class="dropdown-item my-btn-9">View TP NG with QAT</a></li>'
                            + '<li><a class="dropdown-item my-btn-10">View TP MECHA</a></li>'
                            + '</ul></div>';
                    }
                }
            ],
            createdRow: function (row, data) {
                // Status pill
                const statusText = data?.status || '';
                if (typeof colorMapping === 'object' && colorMapping.hasOwnProperty(statusText)) {
                    const cell = $('td', row).eq(0);
                    const color = colorMapping[statusText];
                    const span = $('<span>').text(statusText).css({
                        display: 'inline-block',
                        padding: '5px 10px',
                        borderRadius: '20px',
                        backgroundColor: color,
                        color: 'white',
                        fontWeight: 'bold',
                        whiteSpace: 'nowrap',
                        width: '100%',
                        textAlign: 'center'
                    });
                    cell.empty().append(span);
                }

                // Highlight special devices
                const cleanedDevices = Array.isArray(special_devices)
                    ? special_devices.map(it => (it.device || '').replace(/\s+/g, ''))
                    : [];
                const devicetext = (data.device || '').replace(/\s+/g, '');
                if (cleanedDevices.includes(devicetext)) {
                    const cell = $('td', row).eq(2);
                    const span = $('<span>').text(devicetext).css({
                        display: 'inline-block',
                        padding: '5px 10px',
                        borderRadius: '20px',
                        backgroundColor: 'blue',
                        color: 'white',
                        fontWeight: 'bold',
                        whiteSpace: 'nowrap',
                        width: '100%',
                        textAlign: 'center'
                    }).addClass('blinking');
                    cell.empty().append(span);
                }

                // Icon substitutions
                $('td', row).each(function () {
                    const val = ($(this).text() || '').trim();
                    if (val === 'N/A') {
                        $(this).html('<i class="fa fa-minus" style="color:black; font-size: 200%"></i>');
                    } else if (val === 'DONE-GREEN') {
                        $(this).html('<i class="fa-solid fa-circle" style="color:darkgreen; font-size: 200%"></i>');
                    } else if (val === 'DONE-RED') {
                        $(this).html('<i class="fa-solid fa-circle" style="color:crimson; font-size: 200%"></i>');
                    } else if (val === 'PENDING') {
                        $(this).html('<i class="fa-solid fa-circle-half-stroke" style="color:rgb(237, 120, 6); font-size: 200%"></i>');
                    }
                });
            },
            drawCallback: function () {
                unload_spinner();
            }
        });

        // $('#shipping-floor-filter').off('change.shippingFloor').on('change.shippingFloor', function () {
        //     $('#mytbl3').DataTable().page(0).draw('page');
        // });
    }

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
                    $('#txt_png_actqty').val(data.d[0].tp_actqty1);
                    $('#txt_png_v_pn').val(data.d[0].tp_v_pn1);
                    $('#txt_png_v_n').val(data.d[0].tp_v_n1);
                    $('#txt_png_lotnumber').val(data.d[0].lotnumber);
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
                    $('#txt_png_actqty').val(data.d[0].tpm_actqty);
                    $('#txt_png_v_pn').val(data.d[0].tpm_v_pn);
                    $('#txt_png_v_n').val(data.d[0].tpm_v_n);
                    $('#txt_png_lotnumber').val(data.d[0].lotnumber);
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
        console.log("STARTING TO RETRIEVE IMAGE");
        var filePrefix = basePath.substring(basePath.lastIndexOf('/') + 1);
        var imagePath = new URL(
            "Uploaded_Evidence/" + filePrefix + imgno + ".png",
            window.location.href
        ).href;
        var previewImage = new Image();

        previewImage.onload = function () {
            var newImagePath = imagePath + "?t=" + new Date().getTime();
            $("#png_imgUpload_" + imgno).attr("src", newImagePath);
            console.log("Image found:", newImagePath);
        };
        previewImage.onerror = function () {
            console.log("Image not found, using default.");
            $("#png_imgUpload_" + imgno).attr("src", "default.png");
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
