/// Pashto (`ps`) notification translation strings mirroring `translations/ps/shared.json`.
const Map<String, String> customerNotificationStringsPs = {
  'components.notifications.notifications': 'اطلاعیه‌يي',
  'components.notifications.empty': 'هیڅ اعلان نشته.',
  'components.notifications.mark_all_read': 'ټول لوستل شوي نښه کړئ',
  'components.notifications.delete_all_read': 'ټول لوستل شوي خبرتیاوې حذف کړئ',
  // Categories
  'components.notifications.categories.all': 'ټول',
  'components.notifications.categories.orders': 'سپارښتنې',
  'components.notifications.categories.delivery': 'تحویلي',
  'components.notifications.categories.payments': 'تادیات',
  'components.notifications.categories.support': 'ملاتړ',
  'components.notifications.categories.account': 'حساب',
  'components.notifications.categories.promotions': 'تخفیفونه',
  // Sections
  'components.notifications.sections.order': 'سفارش',
  'components.notifications.sections.orders': 'سپارښتنې',
  'components.notifications.sections.delivery': 'تحویلي',
  'components.notifications.sections.payment': 'تادیه',
  'components.notifications.sections.payments': 'تادیات',
  'components.notifications.sections.support': 'ملاتړ',
  'components.notifications.sections.account': 'حساب',
  'components.notifications.sections.promotions': 'تخفیفونه',
  'components.notifications.sections.join_requests': 'بلنې',
  'components.notifications.sections.system': 'سیسټم',
  // Types: Order
  'components.notifications.types.order.created.title': 'نوی سفارش',
  'components.notifications.types.order.created.body':
      'له :from_branch څخه شاوخوا :amount :currency_code',
  'components.notifications.types.order.placed.title': 'سپارښتنه ثبت شوه',
  'components.notifications.types.order.placed.body':
      'ستاسو سپارښتنه :order_number د :amount :currency_code لپاره ثبت شوه.',
  'components.notifications.types.order.confirmed.title': 'سپارښتنه تایید شوه',
  'components.notifications.types.order.confirmed.body':
      'ستاسو سپارښتنه :order_number د :branch_name لخوا تایید شوه.',
  'components.notifications.types.order.status_updated.title':
      'د سپارښتنې حالت تازه شو',
  'components.notifications.types.order.status_updated.body':
      'د سپارښتنې :order_number حالت :status ته بدل شو.',
  'components.notifications.types.order.cancelled.title': 'سپارښتنه لغوه شوه',
  'components.notifications.types.order.cancelled.body':
      'سپارښتنه :order_number لغوه شوه.',
  'components.notifications.types.order.completed.title': 'سپارښتنه بشپړه شوه',
  'components.notifications.types.order.completed.body':
      'سپارښتنه :order_number بشپړه شوه.',
  // Types: Delivery
  'components.notifications.types.delivery.customer_picked_up.title':
      'سپارښتنه ولېږل شوه',
  'components.notifications.types.delivery.customer_picked_up.body':
      'ستاسو سپارښتنه :order_number پر لاره ده.',
  'components.notifications.types.delivery.shipped.title':
      'سپارښتنه ولېږدول شوه',
  'components.notifications.types.delivery.shipped.body':
      'ستاسو سپارښتنه :order_number ولېږدول شوه.',
  'components.notifications.types.delivery.out_for_delivery.title':
      'تحویلۍ ته چمتو',
  'components.notifications.types.delivery.out_for_delivery.body':
      'ستاسو سپارښتنه :order_number تحویلۍ ته وتلې ده.',
  'components.notifications.types.delivery.delivered.title':
      'سپارښتنه وسپارل شوه',
  'components.notifications.types.delivery.delivered.body':
      'ستاسو سپارښتنه :order_number وسپارل شوه.',
  'components.notifications.types.delivery.status_updated.title':
      'د تحویلۍ تازه معلومات',
  'components.notifications.types.delivery.status_updated.body':
      'د سپارښتنې :order_number د تحویلۍ حالت اوس :status دی.',
  // Types: Payments
  'components.notifications.types.payments.received.title': 'تادیه ترلاسه شوه',
  'components.notifications.types.payments.received.body':
      'د :order_number لپاره :amount :currency_code تادیه ترلاسه شوه.',
  'components.notifications.types.payment.received.title': 'تادیه ترلاسه شوه',
  'components.notifications.types.payment.received.body':
      'د :order_number لپاره :amount :currency_code تادیه ترلاسه شوه.',
  'components.notifications.types.payments.failed.title': 'تادیه ناکامه شوه',
  'components.notifications.types.payments.failed.body':
      'د :order_number تادیه بشپړه نه شوه.',
  'components.notifications.types.payments.refunded.title':
      'تادیه بېرته ورکړل شوه',
  'components.notifications.types.payments.refunded.body':
      'د :order_number لپاره :amount :currency_code بېرته ورکړل شول.',
  // Types: Support
  'components.notifications.types.support.reply.title': 'د ملاتړ غوښتنې ځواب',
  'components.notifications.types.support.reply.body':
      'د :ticket_number غوښتنې لپاره نوی ځواب راغلی دی.',
  'components.notifications.types.support.status_updated.title':
      'د ملاتړ غوښتنه تازه شوه',
  'components.notifications.types.support.status_updated.body':
      'د :ticket_number غوښتنې حالت :status ته بدل شو.',
  // Types: Account & Promotions
  'components.notifications.types.account.security_alert.title':
      'امنیتي خبرتیا',
  'components.notifications.types.account.security_alert.body':
      'ستاسو حساب ته نوی ننوتل وموندل شو.',
  'components.notifications.types.account.join_request.title': 'د څانګې بلنه',
  'components.notifications.types.account.join_request.body':
      'تاسو د :branch_name لخوا د څانګې بلنه ترلاسه کړې.',
  'components.notifications.types.promotions.offer.title': 'ځانګړی تخفیف',
  'components.notifications.types.promotions.offer.body':
      'په لایتناهي کې نوي تخفیفونه وګورئ.',
};
