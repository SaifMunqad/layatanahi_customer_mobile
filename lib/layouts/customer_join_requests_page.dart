import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_card.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/data_manager/tab_page_fetchers.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Displays branch join invitations received by the signed-in customer
/// (`join_requests` deep link target).
class CustomerJoinRequestsPage extends StatefulWidget {
  final Color brandColor;
  final int? initialRequestId;

  const CustomerJoinRequestsPage({
    super.key,
    this.brandColor = Colors.cyan,
    this.initialRequestId,
  });

  @override
  State<CustomerJoinRequestsPage> createState() =>
      _CustomerJoinRequestsPageState();
}

class _CustomerJoinRequestsPageState extends State<CustomerJoinRequestsPage> {
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _requests = [];
  int? _busyRequestId;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final res = await ApiService.instance.get('/v1/customer/join-requests');
    if (!mounted) return;
    if (res.isSuccess && res.data != null) {
      final list = _extractList(res.data);
      setState(() {
        _requests = list;
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
        _error = sanitizeUserErrorMessage(
          res.message,
          fallback: 'Unable to load branch invitations. Please try again.',
        );
      });
    }
  }

  static List<Map<String, dynamic>> _extractList(dynamic data) {
    List? raw;
    if (data is List) {
      raw = data;
    } else if (data is Map) {
      if (data['data'] is List) {
        raw = data['data'] as List;
      } else if (data['data'] is Map && (data['data'] as Map)['data'] is List) {
        raw = (data['data'] as Map)['data'] as List;
      } else if (data['requests'] is List) {
        raw = data['requests'] as List;
      }
    }
    return (raw ?? const [])
        .whereType<Map>()
        .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
        .toList();
  }

  Future<void> _respond(int requestId, {required bool accept}) async {
    setState(() => _busyRequestId = requestId);
    final action = accept ? 'accept' : 'reject';
    var res = await ApiService.instance.post(
      '/v1/customer/join-requests/$requestId/$action',
    );
    if (!res.isSuccess && res.statusCode == 404) {
      res = await ApiService.instance.patch(
        '/v1/customer/join-requests/$requestId/${accept ? 'approve' : 'decline'}',
      );
    }
    if (!mounted) return;
    setState(() => _busyRequestId = null);
    if (res.isSuccess) {
      AppToast.success(
        accept ? 'Branch invitation accepted.' : 'Branch invitation declined.',
      );
      await _loadRequests();
    } else {
      AppToast.error(res.message ?? 'Could not update invitation.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hPadding = AppResponsive.horizontalPadding(context, defaultPadding: 16);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Branch Join Invitations',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadRequests,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _requests.isEmpty
                ? ListView(
                    padding: EdgeInsets.all(hPadding),
                    children: [
                      const SizedBox(height: 80),
                      Icon(
                        Icons.group_add_outlined,
                        size: 64,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _error ?? 'No branch join invitations right now.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isDark
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: EdgeInsets.all(hPadding),
                    itemCount: _requests.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final req = _requests[index];
                      final id = (req['id'] as num?)?.toInt() ??
                          int.tryParse(req['id']?.toString() ?? '') ??
                          0;
                      final isHighlighted =
                          widget.initialRequestId != null &&
                              widget.initialRequestId == id;
                      final branchName =
                          (req['branch_name'] ??
                                  (req['branch'] is Map
                                      ? (req['branch'] as Map)['name']
                                      : null) ??
                                  'Business Branch')
                              .toString();
                      final businessName =
                          (req['business_name'] ??
                                  (req['business'] is Map
                                      ? (req['business'] as Map)['name']
                                      : null) ??
                                  '')
                              .toString();
                      final status =
                          (req['status'] ?? 'pending').toString().toLowerCase();
                      final isPending = status == 'pending';
                      final isBusy = _busyRequestId == id;

                      return AppCard(
                        borderColor: isHighlighted ? widget.brandColor : null,
                        borderWidth: isHighlighted ? 1.8 : 1.0,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    branchName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        widget.brandColor.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    status.toUpperCase(),
                                    style: TextStyle(
                                      color: widget.brandColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (businessName.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                businessName,
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.grey.shade300
                                      : Colors.grey.shade700,
                                ),
                              ),
                            ],
                            if (isPending && id > 0) ...[
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: isBusy
                                          ? null
                                          : () => _respond(id, accept: false),
                                      child: const Text('Decline'),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: FilledButton(
                                      onPressed: isBusy
                                          ? null
                                          : () => _respond(id, accept: true),
                                      child: isBusy
                                          ? const SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Text('Accept'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
