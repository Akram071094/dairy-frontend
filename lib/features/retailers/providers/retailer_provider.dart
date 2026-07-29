import 'package:flutter/foundation.dart';
import 'package:dairy_frontend/core/network/api_exceptions.dart';
import 'package:dairy_frontend/features/retailers/services/retailer_service.dart';
import 'package:dairy_frontend/features/retailers/models/retailer_models.dart';

class RetailerProvider extends ChangeNotifier {
  final RetailerService _service;

  RetailerProvider({required RetailerService retailerService}) : _service = retailerService;

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  List<Retailer> _retailers = [];
  List<BusinessCategory> _businessCategories = [];
  Retailer? _selectedRetailer;
  RetailerWorkspace? _workspace;
  OutstandingSummary? _outstanding;
  List<CreditHistoryEntry> _creditHistory = [];

  bool _isLoading = false;
  String? _error;

  List<Retailer> get retailers => _retailers;
  List<BusinessCategory> get businessCategories => _businessCategories;
  Retailer? get selectedRetailer => _selectedRetailer;
  RetailerWorkspace? get workspace => _workspace;
  OutstandingSummary? get outstanding => _outstanding;
  List<CreditHistoryEntry> get creditHistory => _creditHistory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get totalRetailers => _retailers.length;
  int get activeRetailers => _retailers.where((r) => r.status == RetailerStatus.active).length;

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  void _setError(String? v) {
    _error = v;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSelection() {
    _selectedRetailer = null;
    _workspace = null;
    _outstanding = null;
    _creditHistory = [];
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Retailers
  // ---------------------------------------------------------------------------

  Future<void> loadRetailers({String? search, String? status}) async {
    _setLoading(true);
    _setError(null);
    try {
      _retailers = await _service.getRetailers(search: search, status: status);
      _setLoading(false);
    } on ApiException catch (e) {
      _setError(e.message);
      _setLoading(false);
    } catch (_) {
      _setError('Unable to load retailers');
      _setLoading(false);
    }
  }

  Future<void> loadRetailerDetail(String id) async {
    _setLoading(true);
    _setError(null);
    try {
      _selectedRetailer = await _service.getRetailer(id);
      _setLoading(false);
    } on ApiException catch (e) {
      _setError(e.message);
      _setLoading(false);
    } catch (_) {
      _setError('Unable to load retailer details');
      _setLoading(false);
    }
  }

  Future<String?> createRetailer(RetailerCreateRequest req) async {
    _setError(null);
    try {
      final retailer = await _service.createRetailer(req);
      _retailers.insert(0, retailer);
      notifyListeners();

      try {
        await _service.activateRetailer(retailer.id);
        final activated = await _service.getRetailer(retailer.id);
        final idx = _retailers.indexWhere((r) => r.id == retailer.id);
        if (idx >= 0) _retailers[idx] = activated;
        _selectedRetailer = activated;
        notifyListeners();
      } on ApiException {
        return 'Retailer created as draft. Activate it from the retailer detail screen.';
      }

      return null;
    } on DuplicateException {
      return 'A retailer with this information already exists';
    } on ValidationException catch (e) {
      return e.message;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to create retailer';
    }
  }

  Future<String?> updateRetailer(String id, RetailerUpdateRequest req) async {
    _setError(null);
    try {
      final retailer = await _service.updateRetailer(id, req);
      final idx = _retailers.indexWhere((r) => r.id == id);
      if (idx >= 0) _retailers[idx] = retailer;
      _selectedRetailer = retailer;
      notifyListeners();
      return null;
    } on ValidationException catch (e) {
      return e.message;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to update retailer';
    }
  }

  Future<String?> archiveRetailer(String id) async {
    _setError(null);
    try {
      await _service.archiveRetailer(id);
      _retailers.removeWhere((r) => r.id == id);
      if (_selectedRetailer?.id == id) _selectedRetailer = null;
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to archive retailer';
    }
  }

  Future<String?> activateRetailer(String id) async {
    _setError(null);
    try {
      await _service.activateRetailer(id);
      await loadRetailerDetail(id);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to activate retailer';
    }
  }

  // ---------------------------------------------------------------------------
  // Business Categories
  // ---------------------------------------------------------------------------

  Future<void> loadBusinessCategories() async {
    try {
      _businessCategories = await _service.getBusinessCategories();
      notifyListeners();
    } on ApiException catch (e) {
      _setError(e.message);
    } catch (_) {
      _setError('Unable to load business categories');
    }
  }

  Future<BusinessCategory?> createBusinessCategory(String name) async {
    try {
      final category = await _service.createBusinessCategory(name);
      _businessCategories.add(category);
      notifyListeners();
      return category;
    } on ApiException catch (e) {
      _setError(e.message);
      return null;
    } catch (_) {
      _setError('Unable to create business category');
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Duplicate Check
  // ---------------------------------------------------------------------------

  Future<DuplicateCheckResult?> checkDuplicate(Map<String, dynamic> criteria) async {
    try {
      return await _service.checkDuplicate(criteria);
    } on ApiException catch (e) {
      _setError(e.message);
      return null;
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Workspace
  // ---------------------------------------------------------------------------

  Future<void> loadWorkspace(String id) async {
    _setLoading(true);
    _setError(null);
    try {
      _workspace = await _service.getWorkspace(id);
      _selectedRetailer = _workspace!.retailer;
      _setLoading(false);
    } on ApiException catch (e) {
      _setError(e.message);
      _setLoading(false);
    } catch (e) {
      _setError('Unable to load workspace: ${e.toString()}');
      _setLoading(false);
    }
  }

  // ---------------------------------------------------------------------------
  // Contacts
  // ---------------------------------------------------------------------------

  Future<String?> addContact(String retailerId, RetailerContactRequest req) async {
    _setError(null);
    try {
      final contact = await _service.addContact(retailerId, req);
      if (_workspace != null) {
        _workspace = RetailerWorkspace(
          retailer: _workspace!.retailer,
          contacts: [..._workspace!.contacts, contact],
          addresses: _workspace!.addresses,
          deliveryPreference: _workspace!.deliveryPreference,
          collectionPreference: _workspace!.collectionPreference,
          creditProfile: _workspace!.creditProfile,
        );
        notifyListeners();
      }
      return null;
    } on DuplicateException {
      return 'A contact with this mobile number already exists';
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to add contact';
    }
  }

  Future<String?> updateContact(String retailerId, String contactId, Map<String, dynamic> data) async {
    _setError(null);
    try {
      final contact = await _service.updateContact(retailerId, contactId, data);
      if (_workspace != null) {
        final contacts = _workspace!.contacts.map((c) => c.id == contactId ? contact : c).toList();
        _workspace = RetailerWorkspace(
          retailer: _workspace!.retailer,
          contacts: contacts,
          addresses: _workspace!.addresses,
          deliveryPreference: _workspace!.deliveryPreference,
          collectionPreference: _workspace!.collectionPreference,
          creditProfile: _workspace!.creditProfile,
        );
        notifyListeners();
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to update contact';
    }
  }

  Future<String?> deactivateContact(String retailerId, String contactId) async {
    _setError(null);
    try {
      await _service.deactivateContact(retailerId, contactId);
      if (_workspace != null) {
        _workspace = RetailerWorkspace(
          retailer: _workspace!.retailer,
          contacts: _workspace!.contacts.where((c) => c.id != contactId).toList(),
          addresses: _workspace!.addresses,
          deliveryPreference: _workspace!.deliveryPreference,
          collectionPreference: _workspace!.collectionPreference,
          creditProfile: _workspace!.creditProfile,
        );
        notifyListeners();
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to deactivate contact';
    }
  }

  // ---------------------------------------------------------------------------
  // Addresses
  // ---------------------------------------------------------------------------

  Future<String?> addAddress(String retailerId, RetailerAddressRequest req) async {
    _setError(null);
    try {
      final address = await _service.addAddress(retailerId, req);
      if (_workspace != null) {
        _workspace = RetailerWorkspace(
          retailer: _workspace!.retailer,
          contacts: _workspace!.contacts,
          addresses: [..._workspace!.addresses, address],
          deliveryPreference: _workspace!.deliveryPreference,
          collectionPreference: _workspace!.collectionPreference,
          creditProfile: _workspace!.creditProfile,
        );
        notifyListeners();
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to add address';
    }
  }

  Future<String?> updateAddress(String retailerId, String addressId, Map<String, dynamic> data) async {
    _setError(null);
    try {
      final address = await _service.updateAddress(retailerId, addressId, data);
      if (_workspace != null) {
        final addresses = _workspace!.addresses.map((a) => a.id == addressId ? address : a).toList();
        _workspace = RetailerWorkspace(
          retailer: _workspace!.retailer,
          contacts: _workspace!.contacts,
          addresses: addresses,
          deliveryPreference: _workspace!.deliveryPreference,
          collectionPreference: _workspace!.collectionPreference,
          creditProfile: _workspace!.creditProfile,
        );
        notifyListeners();
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to update address';
    }
  }

  Future<String?> archiveAddress(String retailerId, String addressId) async {
    _setError(null);
    try {
      await _service.archiveAddress(retailerId, addressId);
      if (_workspace != null) {
        _workspace = RetailerWorkspace(
          retailer: _workspace!.retailer,
          contacts: _workspace!.contacts,
          addresses: _workspace!.addresses.where((a) => a.id != addressId).toList(),
          deliveryPreference: _workspace!.deliveryPreference,
          collectionPreference: _workspace!.collectionPreference,
          creditProfile: _workspace!.creditProfile,
        );
        notifyListeners();
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to archive address';
    }
  }

  // ---------------------------------------------------------------------------
  // Delivery Preferences
  // ---------------------------------------------------------------------------

  Future<String?> upsertDeliveryPreferences(String retailerId, DeliveryPreferencesRequest req) async {
    _setError(null);
    try {
      final prefs = await _service.upsertDeliveryPreferences(retailerId, req);
      if (_workspace != null) {
        _workspace = RetailerWorkspace(
          retailer: _workspace!.retailer,
          contacts: _workspace!.contacts,
          addresses: _workspace!.addresses,
          deliveryPreference: prefs,
          collectionPreference: _workspace!.collectionPreference,
          creditProfile: _workspace!.creditProfile,
        );
        notifyListeners();
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to save delivery preferences';
    }
  }

  // ---------------------------------------------------------------------------
  // Collection Preferences
  // ---------------------------------------------------------------------------

  Future<String?> upsertCollectionPreferences(String retailerId, CollectionPreferencesRequest req) async {
    _setError(null);
    try {
      final prefs = await _service.upsertCollectionPreferences(retailerId, req);
      if (_workspace != null) {
        _workspace = RetailerWorkspace(
          retailer: _workspace!.retailer,
          contacts: _workspace!.contacts,
          addresses: _workspace!.addresses,
          deliveryPreference: _workspace!.deliveryPreference,
          collectionPreference: prefs,
          creditProfile: _workspace!.creditProfile,
        );
        notifyListeners();
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to save collection preferences';
    }
  }

  // ---------------------------------------------------------------------------
  // Credit Profile
  // ---------------------------------------------------------------------------

  Future<String?> saveCreditProfile(String retailerId, CreditProfileRequest req) async {
    _setError(null);
    try {
      final profile = await _service.saveCreditProfile(retailerId, req);
      if (_workspace != null) {
        _workspace = RetailerWorkspace(
          retailer: _workspace!.retailer,
          contacts: _workspace!.contacts,
          addresses: _workspace!.addresses,
          deliveryPreference: _workspace!.deliveryPreference,
          collectionPreference: _workspace!.collectionPreference,
          creditProfile: profile,
        );
        notifyListeners();
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to save credit profile';
    }
  }

  // ---------------------------------------------------------------------------
  // Outstanding
  // ---------------------------------------------------------------------------

  Future<void> loadOutstanding(String retailerId) async {
    try {
      _outstanding = await _service.getOutstanding(retailerId);
      notifyListeners();
    } on ApiException catch (e) {
      _setError(e.message);
    } catch (_) {
      _setError('Unable to load outstanding');
    }
  }

  // ---------------------------------------------------------------------------
  // Credit History
  // ---------------------------------------------------------------------------

  Future<void> loadCreditHistory(String retailerId) async {
    try {
      _creditHistory = await _service.getCreditHistory(retailerId);
      notifyListeners();
    } on ApiException catch (e) {
      _setError(e.message);
    } catch (_) {
      _setError('Unable to load credit history');
    }
  }
}
