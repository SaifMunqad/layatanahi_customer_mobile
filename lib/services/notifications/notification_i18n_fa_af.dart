/// Dari (`fa_AF`) notification translation strings mirroring `translations/fa_AF/shared.json`.
const Map<String, String> customerNotificationStringsFaAf = {
  'components.notifications.notifications': 'اطلاعیه‌ها',
  'components.notifications.empty': 'پیام ندارید',
  'components.notifications.mark_all_read': 'همه را خوانده علامت بزن',
  'components.notifications.delete_all_read': 'حذف همه اعلان‌های خوانده‌شده',
  // Categories
  'components.notifications.categories.all': 'همه',
  'components.notifications.categories.orders': 'سفارش‌ها',
  'components.notifications.categories.delivery': 'تحویل',
  'components.notifications.categories.payments': 'پرداخت‌ها',
  'components.notifications.categories.support': 'پشتیبانی',
  'components.notifications.categories.account': 'حساب کاربری',
  'components.notifications.categories.promotions': 'تخفیف‌ها',
  // Sections
  'components.notifications.sections.order': 'سفارش',
  'components.notifications.sections.orders': 'سفارش‌ها',
  'components.notifications.sections.delivery': 'تحویل',
  'components.notifications.sections.payment': 'پرداخت',
  'components.notifications.sections.payments': 'پرداخت‌ها',
  'components.notifications.sections.support': 'پشتیبانی',
  'components.notifications.sections.account': 'حساب',
  'components.notifications.sections.promotions': 'تخفیف‌ها',
  'components.notifications.sections.join_requests': 'دعوت‌نامه‌ها',
  'components.notifications.sections.system': 'سیستم',
  // Types: Order
  'components.notifications.types.order.created.title': 'سفارش جدید',
  'components.notifications.types.order.created.body':
      'از :from_branch حدود :amount :currency_code',
  'components.notifications.types.order.placed.title': 'سفارش ثبت شد',
  'components.notifications.types.order.placed.body':
      'سفارش :order_number به مبلغ :amount :currency_code ثبت شد.',
  'components.notifications.types.order.confirmed.title': 'سفارش تایید شد',
  'components.notifications.types.order.confirmed.body':
      'سفارش :order_number توسط :branch_name تایید شد.',
  'components.notifications.types.order.status_updated.title':
      'وضعیت سفارش به‌روزرسانی شد',
  'components.notifications.types.order.status_updated.body':
      'وضعیت سفارش :order_number به :status تغییر کرد.',
  'components.notifications.types.order.cancelled.title': 'سفارش لغو شد',
  'components.notifications.types.order.cancelled.body':
      'سفارش :order_number لغو شد.',
  'components.notifications.types.order.completed.title': 'سفارش تکمیل شد',
  'components.notifications.types.order.completed.body':
      'سفارش :order_number تکمیل گردید.',
  // Types: Delivery
  'components.notifications.types.delivery.customer_picked_up.title':
      'سفارش ارسال شد',
  'components.notifications.types.delivery.customer_picked_up.body':
      'سفارش :order_number در مسیر تحویل است.',
  'components.notifications.types.delivery.shipped.title': 'سفارش فرستاده شد',
  'components.notifications.types.delivery.shipped.body':
      'سفارش :order_number ارسال گردید.',
  'components.notifications.types.delivery.out_for_delivery.title':
      'آماده تحویل',
  'components.notifications.types.delivery.out_for_delivery.body':
      'سفارش :order_number برای تحویل خارج شده است.',
  'components.notifications.types.delivery.delivered.title':
      'سفارش تحویل داده شد',
  'components.notifications.types.delivery.delivered.body':
      'سفارش :order_number تحویل داده شد.',
  'components.notifications.types.delivery.status_updated.title':
      'به‌روزرسانی تحویل',
  'components.notifications.types.delivery.status_updated.body':
      'وضعیت تحویل سفارش :order_number اکنون :status است.',
  // Types: Payments
  'components.notifications.types.payments.received.title': 'پرداخت دریافت شد',
  'components.notifications.types.payments.received.body':
      'پرداخت :amount :currency_code برای سفارش :order_number دریافت شد.',
  'components.notifications.types.payment.received.title': 'پرداخت دریافت شد',
  'components.notifications.types.payment.received.body':
      'پرداخت :amount :currency_code برای سفارش :order_number دریافت شد.',
  'components.notifications.types.payments.failed.title': 'پرداخت ناموفق',
  'components.notifications.types.payments.failed.body':
      'پرداخت برای سفارش :order_number تکمیل نشد.',
  'components.notifications.types.payments.refunded.title': 'بازپرداخت انجام شد',
  'components.notifications.types.payments.refunded.body':
      'مبلغ :amount :currency_code برای سفارش :order_number بازپرداخت شد.',
  // Types: Support
  'components.notifications.types.support.reply.title': 'پاسخ تیکت پشتیبانی',
  'components.notifications.types.support.reply.body':
      'پاسخ جدید برای تیکت :ticket_number ثبت شد.',
  'components.notifications.types.support.status_updated.title':
      'وضعیت تیکت تغییر کرد',
  'components.notifications.types.support.status_updated.body':
      'وضعیت تیکت :ticket_number به :status تغییر یافت.',
  // Types: Account & Promotions
  'components.notifications.types.account.security_alert.title': 'هشدار امنیتی',
  'components.notifications.types.account.security_alert.body':
      'ورود جدید به حساب کاربری شما شناسایی شد.',
  'components.notifications.types.account.join_request.title': 'دعوت‌نامه شعبه',
  'components.notifications.types.account.join_request.body':
      'دعوت‌نامه پیوستن از طرف :branch_name دریافت کردید.',
  'components.notifications.types.promotions.offer.title': 'پیشنهاد ویژه',
  'components.notifications.types.promotions.offer.body':
      'جدیدترین تخفیف‌ها را در لایتناهی ببینید.',
};
