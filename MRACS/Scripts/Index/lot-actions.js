    function addlot() {
        load_spinner();
        var url;
        var data;
        var method;

        url = 'index.aspx/addlot';
        data = JSON.stringify($("#frm_addlot").find(":input").serializeJSON());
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
                    refreshDekiOverdueLots();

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
        data = JSON.stringify($("#frm_addlot").find(":input").serializeJSON());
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
                    refreshDekiOverdueLots();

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
        data = JSON.stringify($("#frm_editlot").find(":input").serializeJSON());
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
            url: '../Loads/load_special_device.aspx',
            dataType: 'json',
            type: 'GET',
            contentType: 'application/json; charset=utf-8',
            success: function (data) {
                special_devices = data;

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
        const started = performance.now();

        $.ajax({
            type: "POST",
            url: "../Loads/loadalldata.aspx/GetFilters",
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response, status, xhr) {
                const parseStart = performance.now();
                const filters = JSON.parse(response.d);
                const parseMs = performance.now() - parseStart;
                const renderStart = performance.now();

                // Use DOM serialization to safely escape values, then replace each select once.
                function optionsHtml(values, allLabel) {
                    const options = [new Option(allLabel, "").outerHTML];
                    values.forEach(value => options.push(new Option(value, value).outerHTML));
                    return options.join("");
                }

                $('#package-filter1').html(optionsHtml(filters.Packages, "All Packages"));
                $('#device-filter1').html(optionsHtml(filters.Devices, "All Devices"));
                $('#location-filter1').html(optionsHtml(filters.Locations, "All Locations"));

                console.info("MRACS filters", {
                    serverTiming: xhr.getResponseHeader("Server-Timing"),
                    parseMs: Number(parseMs.toFixed(2)),
                    renderMs: Number((performance.now() - renderStart).toFixed(2)),
                    totalMs: Number((performance.now() - started).toFixed(2))
                });
            },
            error: function (xhr) {
                console.error("MRACS filter loading failed. Reload the page to retry. HTTP " + xhr.status);
            }
        });
    }
    // Added By 13999
    // Added Clear Filters For Easy UX With Login Verification
    $('#btnClearDekiFilters').on('click', function () {
        if (!fname && !lname) {
            Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!"
            });
            return;
        }

        $('#lottype-filter, #package-filter, #device-filter, #txt_lotslipqr_search1').val('');
        $('#clear-search2').hide();

        // Reset all filters together and reload the first page only once.
        if ($.fn.DataTable.isDataTable('#mytbl4')) {
            $('#mytbl4').DataTable().search('').draw();
        }
    });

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


