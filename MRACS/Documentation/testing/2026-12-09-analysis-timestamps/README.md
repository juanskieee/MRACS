# MRACS analysis timestamp test evidence — 2026-12-09

**Synthetic test data — not production inspection results.**

- Source: [Full SSMS output](https://github.com/juanskieee/MRACS/issues/2#issuecomment-7537128163), posted December 9, 2026 at 09:31:43 Philippine time.
- Earlier [timestamp verification output](https://github.com/juanskieee/MRACS/issues/2#issuecomment-7537018437) identifies the same nine IDs under the original test lot number `TSTSV00001`. The latest output identifies them as `TEST0NLY01`; the rename operation and required-forms table were not captured.
- Database in source query: `QC_DB.dbo.MRACS_data`.
- Lot: `TEST0NLY01`; marker: `MRACS_ANALYSIS_SAVE_TEST`; IDs: 885374–885382.
- Archived source output: [mracs-data.tsv](mracs-data.tsv) — all 226 columns and all nine rows, preserving literal NULL and empty fields exactly as posted.
- Original [timestamp implementation PR #52](https://github.com/juanskieee/MRACS/pull/52); [Excel layout PR #53](https://github.com/juanskieee/MRACS/pull/53).

## Recorded results

All nine rows have the same timestamp values.

| Form | Column | Recorded date/time | Result |
|---|---|---|---|
| PNASHI NG | `png_dateupdated` | 2026-12-09 09:19:17.000 | Recorded successfully |
| OS NG | `ong_dateupdated` | 2026-12-09 09:20:06.000 | Recorded successfully |
| FT A1 | `ft_a1_dateupdated` | 2026-12-09 09:21:08.000 | Recorded successfully |
| FT A2 | `ft_a2_dateupdated` | 2026-12-09 09:23:07.000 | Recorded successfully |
| FT A3 | `ft_a3_dateupdated` | 2026-12-09 09:23:40.000 | Recorded successfully |
| FT A4 | `ft_a4_dateupdated` | 2026-12-09 09:24:00.000 | Recorded successfully |
| FT A5 | `ft_a5_dateupdated` | 2026-12-09 09:24:16.000 | Recorded successfully |
| TP NG with QAT | `tp_dateupdated` | NULL | Not tested — user unable to edit/save |
| TP NG DEKI | `tp_dateupdated1` | 2026-12-09 09:24:50.000 | Recorded successfully |
| TP MECHA NG | `tpm_dateupdated` | NULL | Not tested — user unable to edit/save |
| Master timestamp | `last_update` | 2026-12-09 09:24:50.000 | Matches latest recorded form save |

**Observed result: 8 of 10 form timestamps populated; 2 unverified.** The user reported being unable to edit/save those two forms. NULLs are retained, not filled artificially. The source is a user-posted final database snapshot; it does not establish a separate before/after comparison for every save or verify Excel rendering.

## Preservation

The TSV is an archive of the exact posted data, not an executable seed script or a database backup. It contains internal employee-number fields; keep it within the private repository and authorized reviewers. Do not alter original timestamps, represent synthetic records as actual inspection results, or restore the rows into production merely for documentation.

No live database change was performed by archiving this evidence. Confirm the currently renamed lot and corresponding required-forms records with the DBA before any eventual authorized cleanup; the old cleanup script targets the original lot number and should not be reused unchanged.

## Future cleanup

Use [cleanup-test-lot.sql](cleanup-test-lot.sql) only after authorized approval to remove the temporary live fixture. It defaults to a read-only preview, checks both the renamed and original lot numbers, matches all nine archived IDs and test markers, and requires the operator to confirm the exact required-forms row ID. Review any dependencies first; it refuses unexpected shipping records or a mismatched fixture. No evidence file is deleted. The script is statically reviewed but has not been run against SQL Server. Do not execute it now if the test lot is still needed.
