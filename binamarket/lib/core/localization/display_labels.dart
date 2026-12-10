import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'package:binamarket/core/locations/commune_model.dart';
import 'package:binamarket/features/delivery/logic/delivery_state.dart';
import 'package:binamarket/l10n/app_localizations.dart';

/// Display-time localization helpers and formatting utilities.
///
/// DB values and domain identifiers stay unchanged; only their UI labels
/// are translated here, with unknown values falling back to the raw string.
abstract final class DisplayLabels {
  static String _toWesternDigits(String input) {
    const eastern = '٠١٢٣٤٥٦٧٨٩';
    const western = '0123456789';
    var out = input;
    for (var i = 0; i < 10; i++) {
      out = out.replaceAll(eastern[i], western[i]);
    }
    return out;
  }

  /// Formats an integer or decimal amount with Western digits and `'DA'` suffix.
  static String formatCurrency(BuildContext context, num value) {
    final l10n = AppLocalizations.of(context);
    final formatted = formatNumber(context, value.round());
    return '$formatted ${l10n.currencyDa}';
  }

  /// Formats a number with Western digits using `intl`.
  static String formatNumber(
    BuildContext context,
    num value, {
    int decimalDigits = 0,
  }) {
    final locale = Localizations.localeOf(context).languageCode;
    final pattern = decimalDigits > 0
        ? '#,##0.${'0' * decimalDigits}'
        : '#,##0';
    final raw = NumberFormat(pattern, locale == 'fr' ? 'fr' : 'en').format(value);
    return _toWesternDigits(raw);
  }

  /// Formats a [DateTime] with `intl` in the active locale using Western digits.
  static String formatDate(BuildContext context, DateTime date) {
    final locale = Localizations.localeOf(context).languageCode;
    final raw = DateFormat.yMMMd(locale).format(date);
    return _toWesternDigits(raw);
  }

  /// Formats a [DateTime] as short day/month/year with Western digits.
  static String formatShortDate(BuildContext context, DateTime date) {
    final locale = Localizations.localeOf(context).languageCode;
    final raw = DateFormat.yMd(locale).format(date);
    return _toWesternDigits(raw);
  }

  /// Returns Arabic commune name when locale is `'ar'` and available.
  static String communeName(BuildContext context, CommuneModel commune) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    if (isAr && commune.arName != null && commune.arName!.trim().isNotEmpty) {
      return commune.arName!;
    }
    return commune.name;
  }

  /// Display label for project phase names.
  static String phaseName(BuildContext context, String raw) {
    final l10n = AppLocalizations.of(context);
    switch (raw) {
      case 'Studies & Permits':
        return l10n.phaseStudiesPermits;
      case 'Foundations':
        return l10n.phaseFoundations;
      case 'Structural Work':
        return l10n.phaseStructuralWork;
      case 'Roofing & Waterproofing':
        return l10n.phaseRoofingWaterproofing;
      case 'Second Fix':
        return l10n.phaseSecondFix;
      case 'Finishes & Exterior':
        return l10n.phaseFinishesExterior;
      default:
        return raw;
    }
  }

  /// Display label for building types (`house`, `villa`, `building`, `commercial`).
  static String buildingType(BuildContext context, String raw) {
    final l10n = AppLocalizations.of(context);
    switch (raw.toLowerCase()) {
      case 'house':
        return l10n.buildingTypeHouse;
      case 'villa':
        return l10n.buildingTypeVilla;
      case 'building':
        return l10n.buildingTypeBuilding;
      case 'commercial':
        return l10n.buildingTypeCommercial;
      default:
        return raw;
    }
  }

  /// Display label for order statuses.
  static String orderStatus(BuildContext context, String raw) {
    final l10n = AppLocalizations.of(context);
    switch (raw.toLowerCase()) {
      case 'draft':
        return l10n.orderStatusDraft;
      case 'pending':
        return l10n.orderStatusPending;
      case 'confirmed':
        return l10n.orderStatusConfirmed;
      case 'shipped':
        return l10n.orderStatusShipped;
      case 'delivered':
        return l10n.orderStatusDelivered;
      case 'cancelled':
        return l10n.orderStatusCancelled;
      default:
        return raw;
    }
  }

  /// Display label for delivery methods (`direct`, `pickup`).
  static String deliveryMethod(BuildContext context, String raw) {
    final l10n = AppLocalizations.of(context);
    switch (raw.toLowerCase()) {
      case 'direct':
        return l10n.deliveryMethodDirect;
      case 'pickup':
        return l10n.deliveryMethodPickup;
      default:
        return raw;
    }
  }

  /// Display label for payment methods (`edahabia`, `cib`, `cash`).
  static String paymentMethod(BuildContext context, String raw) {
    final l10n = AppLocalizations.of(context);
    switch (raw.toLowerCase()) {
      case 'edahabia':
        return l10n.paymentMethodEdahabia;
      case 'cib':
        return l10n.paymentMethodCib;
      case 'cash':
        return l10n.paymentMethodCash;
      default:
        return raw;
    }
  }

  /// Display label for premium service types (`plan`, `visit`, `study`, `supervision`).
  static String serviceType(BuildContext context, String raw) {
    final l10n = AppLocalizations.of(context);
    switch (raw.toLowerCase()) {
      case 'plan':
        return l10n.serviceTypePlan;
      case 'visit':
        return l10n.serviceTypeVisit;
      case 'study':
        return l10n.serviceTypeStudy;
      case 'supervision':
        return l10n.serviceTypeSupervision;
      default:
        return raw;
    }
  }

  /// Display label for project expense sources (`manual`, `order`).
  static String expenseSource(BuildContext context, String raw) {
    final l10n = AppLocalizations.of(context);
    switch (raw.toLowerCase()) {
      case 'manual':
        return l10n.expenseSourceManual;
      case 'order':
        return l10n.expenseSourceOrder;
      default:
        return raw;
    }
  }

  /// Display label for store product categories.
  static String storeCategory(BuildContext context, String raw) {
    final l10n = AppLocalizations.of(context);
    switch (raw.toLowerCase()) {
      case 'all':
        return l10n.categoryAll;
      case 'cement':
        return l10n.categoryCement;
      case 'steel':
        return l10n.categorySteel;
      case 'aggregates':
        return l10n.categoryAggregates;
      case 'bricks':
        return l10n.categoryBricks;
      default:
        return raw;
    }
  }

  /// Display label for calculator material names.
  static String calculatorMaterialName(BuildContext context, String raw) {
    final l10n = AppLocalizations.of(context);
    switch (raw) {
      case 'Portland Cement':
        return l10n.materialPortlandCement;
      case 'Rebar Steel':
        return l10n.materialRebarSteel;
      case 'Hollow Bricks':
        return l10n.materialHollowBricks;
      case 'Washed Sand':
        return l10n.materialWashedSand;
      case 'Gravel':
        return l10n.materialGravel;
      default:
        return raw;
    }
  }

  /// Display label for notification types (`experts`, `site`, `quotes_orders`).
  static String notificationType(BuildContext context, String? raw) {
    final l10n = AppLocalizations.of(context);
    switch (raw?.toLowerCase()) {
      case 'experts':
        return l10n.notifCategoryExperts;
      case 'site':
        return l10n.notifCategorySite;
      case 'quotes_orders':
      case null:
        return l10n.notifCategoryQuotesOrders;
      default:
        return raw!;
    }
  }

  /// Display label for [OrdersErrorCode].
  static String ordersError(BuildContext context, OrdersErrorCode code) {
    final l10n = AppLocalizations.of(context);
    switch (code) {
      case OrdersErrorCode.invalidQuantity:
        return l10n.errorInvalidQuantity;
      case OrdersErrorCode.noProjectSelected:
        return l10n.errorSelectProject;
      case OrdersErrorCode.emptyOrder:
        return l10n.errorEmptyOrder;
      case OrdersErrorCode.deliveryUnavailable:
        return l10n.errorDeliveryUnavailable;
      case OrdersErrorCode.unexpected:
      case OrdersErrorCode.none:
        return l10n.errorGeneric;
    }
  }
}
