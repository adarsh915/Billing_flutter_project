import '../models/update_tax.dart';

/// Realistic dummy affected counts and result summaries for Update Tax tasks.
abstract final class UpdateTaxDummy {
  static final DateTime defaultFromDateUtc = DateTime.utc(2026, 12, 26);
  static final DateTime defaultToDateUtc = DateTime.utc(2026, 12, 26);

  static const Map<UpdateTaxOption, ({int count, String status, String details})>
      outcomes = {
    UpdateTaxOption.updateTax: (
      count: 64,
      status: 'Updated',
      details: 'Recalculated CGST/SGST slabs on sale bills',
    ),
    UpdateTaxOption.itemIssueUpdate: (
      count: 28,
      status: 'Updated',
      details: 'Synced kitchen & stock issue tax postings',
    ),
    UpdateTaxOption.reNumberBill: (
      count: 42,
      status: 'Renumbered',
      details: 'Re-sequenced daily bill numbers cleanly',
    ),
    UpdateTaxOption.cashOnly: (
      count: 19,
      status: 'Updated',
      details: 'Applied recalculation filter to Cash bills only',
    ),
    UpdateTaxOption.arrangeBillSummary: (
      count: 64,
      status: 'Arranged',
      details: 'Rebuilt bill header & tax summary totals',
    ),
    UpdateTaxOption.removeDuplicateBill: (
      count: 2,
      status: 'Cleaned',
      details: 'Removed 2 duplicate bill entries',
    ),
    UpdateTaxOption.updateHsn: (
      count: 115,
      status: 'Updated',
      details: 'Synced latest HSN codes from Item Master',
    ),
    UpdateTaxOption.updateGroup: (
      count: 96,
      status: 'Updated',
      details: 'Synced item group classifications on transactions',
    ),
  };
}
