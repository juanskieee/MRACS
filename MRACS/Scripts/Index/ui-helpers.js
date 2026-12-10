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
        $('#png_imgUpload_28').attr('src', '../../Assets/Images/default.png');
        $('#png_imgUpload_29').attr('src', '../../Assets/Images/default.png');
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
            url: '../Reports/GeneratePdf.aspx/GeneratePdfFromTemplate', // URL of the WebMethod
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
                window.open(new URL(fileName + separator + 't=' + new Date().getTime(), baseurl).href, '_blank');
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

    // This warning belongs only to the DEKI session, not the ALL role.
    let dekiOverdueRequest = null;

    function clearDekiOverdueWarning() {
        if (dekiOverdueRequest) dekiOverdueRequest.abort();
        $('#deki-overdue-view').addClass('d-none').attr('aria-label', 'Overdue lots');
        $('#deki-overdue-count').addClass('d-none').text('0');
        $('#deki-overdue-retry').addClass('d-none').prop('disabled', false);
        $('#deki-overdue-rows').empty();
        if ($('#deki-overdue-modal').hasClass('show')) $('#deki-overdue-modal').modal('hide');
    }

    function refreshDekiOverdueLots() {
        if (department !== 'DEKI') {
            clearDekiOverdueWarning();
            return;
        }

        if (dekiOverdueRequest) dekiOverdueRequest.abort();

        $('#deki-overdue-retry').prop('disabled', true);
        $('#deki-overdue-rows').empty().append(
            $('<tr>').append($('<td colspan="5">').addClass('text-center text-body-secondary py-3').text('Checking overdue lots...'))
        );
        dekiOverdueRequest = $.ajax({
            url: '../Loads/loadalldata_normal.aspx/GetOverdueSpecialLots',
            type: 'POST',
            contentType: 'application/json; charset=utf-8',
            dataType: 'json',
            data: '{}',
            success: function (response) {
                if (department !== 'DEKI' || !response.d || !response.d.authorized) {
                    clearDekiOverdueWarning();
                    return;
                }

                const rows = $('#deki-overdue-rows').empty();
                $('#deki-overdue-retry').addClass('d-none').prop('disabled', false);
                if (response.d.locationError) {
                    $('#deki-overdue-count').addClass('d-none').text('0');
                    $('#deki-overdue-view').attr('aria-label', 'Overdue lots: account location unavailable');
                    $('<tr>').append($('<td colspan="5">').addClass('text-center text-body-secondary py-3')
                        .text(response.d.locationError)).appendTo(rows);
                    return;
                }

                const lots = response.d.lots;
                $('#deki-overdue-view').attr('aria-label', 'Overdue lots: ' + lots.length);
                $('#deki-overdue-count').text(lots.length).toggleClass('d-none', lots.length === 0);

                if (lots.length === 0) {
                    const row = $('<tr>');
                    $('<td colspan="5">').addClass('text-center text-body-secondary py-3').text('No overdue lots.').appendTo(row);
                    rows.append(row);
                }

                lots.forEach(function (lot) {
                    const missing = [];
                    if (lot.missingOsNg) missing.push('OS NG');
                    if (lot.missingFtNg) missing.push('FT NG');

                    // Use text nodes for database values, never interpolate them into HTML.
                    const row = $('<tr>');
                    $('<td>').addClass('text-start').text(lot.lotNumber).appendTo(row);
                    $('<td>').addClass('text-start').text(lot.firstRegistered).appendTo(row);
                    $('<td>').addClass('text-start').text(lot.location || '—').appendTo(row);
                    $('<td>').addClass('text-center fw-bold').text(lot.ageDays + ' days').appendTo(row);
                    const missingCell = $('<td>').addClass('text-start').appendTo(row);
                    missing.forEach(function (status, index) {
                        if (index > 0) missingCell.append(', ');
                        $('<span>').addClass('d-inline-block align-middle me-1').attr('aria-hidden', 'true')
                            .css({ width: '0.65rem', height: '0.65rem', backgroundColor: colorMapping[status] }).appendTo(missingCell);
                        missingCell.append(document.createTextNode(status));
                    });
                    rows.append(row);
                });

            },
            error: function (xhr, status) {
                if (status === 'abort' || department !== 'DEKI') return;
                const rows = $('#deki-overdue-rows').empty();
                const row = $('<tr>');
                $('<td colspan="5">').addClass('text-center text-body-secondary py-3').text('Unable to check overdue special lots. Please retry.').appendTo(row);
                rows.append(row);
                $('#deki-overdue-count').addClass('d-none').text('0');
                $('#deki-overdue-view').attr('aria-label', 'Overdue lots: check failed');
                $('#deki-overdue-retry').removeClass('d-none').prop('disabled', false);
                console.error('Unable to check overdue DEKI lots.');
            },
            complete: function () {
                dekiOverdueRequest = null;
            }
        });
    }

    function loadNormalOnce() {
        if (!normalLoaded) {
            get_all_normal(); // loadalldata_normal
            loadDevicesDropdown();
            normalLoaded = true;
        }
        refreshDekiOverdueLots();
    }


