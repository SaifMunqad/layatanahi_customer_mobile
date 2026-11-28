/// English notification translation strings mirroring `translations/en/shared.json`.
const Map<String, String> customerNotificationStringsEn = {
  'components.notifications.notifications': 'Notifications',
  'components.notifications.empty': 'No notifications yet.',
  'components.notifications.mark_all_read': 'Mark all as read',
  'components.notifications.delete_all_read': 'Delete all read notifications',
  // Categories
  'components.notifications.categories.all': 'All',
  'components.notifications.categories.orders': 'Orders',
  'components.notifications.categories.delivery': 'Delivery',
  'components.notifications.categories.payments': 'Payments',
  'components.notifications.categories.support': 'Support',
  'components.notifications.categories.account': 'Account',
  'components.notifications.categories.promotions': 'Promotions',
  // Sections
  'components.notifications.sections.order': 'Order',
  'components.notifications.sections.orders': 'Orders',
  'components.notifications.sections.delivery': 'Delivery',
  'components.notifications.sections.payment': 'Payment',
  'components.notifications.sections.payments': 'Payments',
  'components.notifications.sections.support': 'Support',
  'components.notifications.sections.account': 'Account',
  'components.notifications.sections.promotions': 'Promotions',
  'components.notifications.sections.join_requests': 'Invitations',
  'components.notifications.sections.system': 'System',
  // Types: Order
  'components.notifications.types.order.created.title': 'New Order',
  'components.notifications.types.order.created.body':
      'From :from_branch around :amount :currency_code',
  'components.notifications.types.order.placed.title': 'Order Placed',
  'components.notifications.types.order.placed.body':
      'Your order :order_number for :amount :currency_code has been placed.',
  'components.notifications.types.order.confirmed.title': 'Order Confirmed',
  'components.notifications.types.order.confirmed.body':
      'Your order :order_number has been confirmed by :branch_name.',
  'components.notifications.types.order.status_updated.title':
      'Order Status Updated',
  'components.notifications.types.order.status_updated.body':
      'Order :order_number is now :status.',
  'components.notifications.types.order.cancelled.title': 'Order Cancelled',
  'components.notifications.types.order.cancelled.body':
      'Order :order_number has been cancelled.',
  'components.notifications.types.order.completed.title': 'Order Completed',
  'components.notifications.types.order.completed.body':
      'Order :order_number has been completed.',
  // Types: Delivery
  'components.notifications.types.delivery.customer_picked_up.title':
      'Order Picked Up',
  'components.notifications.types.delivery.customer_picked_up.body':
      'Your order :order_number is on the way.',
  'components.notifications.types.delivery.shipped.title': 'Order Shipped',
  'components.notifications.types.delivery.shipped.body':
      'Your order :order_number has been shipped.',
  'components.notifications.types.delivery.out_for_delivery.title':
      'Out for Delivery',
  'components.notifications.types.delivery.out_for_delivery.body':
      'Your order :order_number is out for delivery.',
  'components.notifications.types.delivery.delivered.title': 'Order Delivered',
  'components.notifications.types.delivery.delivered.body':
      'Your order :order_number has been delivered.',
  'components.notifications.types.delivery.status_updated.title':
      'Delivery Update',
  'components.notifications.types.delivery.status_updated.body':
      'Delivery for :order_number is now :status.',
  // Types: Payments
  'components.notifications.types.payments.received.title': 'Payment Received',
  'components.notifications.types.payments.received.body':
      'Payment of :amount :currency_code for :order_number was received.',
  'components.notifications.types.payment.received.title': 'Payment Received',
  'components.notifications.types.payment.received.body':
      'Payment of :amount :currency_code for :order_number was received.',
  'components.notifications.types.payments.failed.title': 'Payment Failed',
  'components.notifications.types.payments.failed.body':
      'Payment for :order_number could not be completed.',
  'components.notifications.types.payments.refunded.title': 'Payment Refunded',
  'components.notifications.types.payments.refunded.body':
      ':amount :currency_code has been refunded for :order_number.',
  // Types: Support
  'components.notifications.types.support.reply.title': 'Support Ticket Reply',
  'components.notifications.types.support.reply.body':
      'New reply on ticket :ticket_number.',
  'components.notifications.types.support.status_updated.title':
      'Support Ticket Updated',
  'components.notifications.types.support.status_updated.body':
      'Ticket :ticket_number status changed to :status.',
  // Types: Account & Promotions
  'components.notifications.types.account.security_alert.title':
      'Security Alert',
  'components.notifications.types.account.security_alert.body':
      'New sign-in detected on your account.',
  'components.notifications.types.account.join_request.title':
      'Branch Invitation',
  'components.notifications.types.account.join_request.body':
      'You received a branch invitation from :branch_name.',
  'components.notifications.types.promotions.offer.title': 'Special Offer',
  'components.notifications.types.promotions.offer.body':
      'Check out the latest promotions on Layatanahi.',
};
