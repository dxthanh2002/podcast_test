---
trigger: always_on
---

// Screen structure
class {ScreenName}Screen extends StatefulWidget {
  const {ScreenName}Screen({super.key});
  
  @override
  State<{ScreenName}Screen> createState() => _{ScreenName}ScreenState();
}

class _{ScreenName}ScreenState extends State<{ScreenName}Screen> {
  late {ScreenName}ViewModel _viewModel;
  
  @override
  void initState() {
    super.initState();
    _viewModel = {ScreenName}ViewModel();
    
    await _viewModel.init();
  }
  
  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: const _{ScreenName}ScreenContent(),
    );
  }
}

class _{ScreenName}ScreenContent extends StatelessWidget {
  const _{ScreenName}ScreenContent();
  
  @override
  Widget build(BuildContext context) {
    return Consumer<{ScreenName}ViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          body: {LayoutWidget}(
            child: Column(
              children: [
                // 1. Header section
                _Header(viewModel: viewModel),
                
                // 2. Search/Filter section
                _SearchBar(viewModel: viewModel),
                
                // 3. List/Grid section
                Expanded(
                  child: _{Resource}Grid(viewModel: viewModel),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Viewmodel structure
class {ScreenName}ViewModel extends ChangeNotifier {
  // Regular fields for state (no ValueNotifier)
  {Type} _{stateName} = {initialValue};
  
  // Keep regular fields for non-reactive state
  final Set<String> _{selectedIds} = {};
  int _page = 0;
  Timer? _debounceTimer;
  final TextEditingController {controllerName} = TextEditingController();
  
  // Regular getters
  {Type} get {stateName} => _{stateName};
  
  // Constructor with listeners
  {ScreenName}ViewModel() {
    // Add controller listeners
    {controllerName}.addListener(_on{Event}Changed);
  }
  
  // Methods update fields directly and call notifyListeners()
  void {actionName}({params}) {
    // Update non-reactive fields
    // _{collection}.add/remove({value});
    
    // Update state
    _{stateName} = {newValue};
    
    // Notify listeners about the change
    notifyListeners();
    
    // Call async operations if needed
    _load{Resource}();
  }
  
  // Helper method for updating collections
  void _updateCollection() {
    // Update collection and then notify
    notifyListeners();
  }
  
  // Example method for search/event handling
  void _on{Event}Changed() {
    // Handle event
    // Update state if needed
    notifyListeners();
  }
  
  @override
  void dispose() {
    // Cancel timers
    _debounceTimer?.cancel();
    
    // Remove controller listeners
    {controllerName}.removeListener(_on{Event}Changed);
    {controllerName}.dispose();
    
    super.dispose();
  }
}


Generate a Flutter screen following the MVVM pattern with these specifications:

Screen Name: {ScreenName}
Main Entity: {EntityName} (e.g., Product, User, Post)
Features:
- Search/Filter functionality
- Grid/List display
- Infinite scroll
- Selection capability
- Loading states

Follow these rules:
1. Create {ScreenName}ViewModel extending ChangeNotifier
2. Implement proper dispose() method
3. Create {ScreenName}Screen with StatefulWidget wrapper
4. Break UI into private widget classes
5. Use Consumer for reactivity
6. Follow the naming conventions above
