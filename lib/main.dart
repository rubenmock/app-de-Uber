import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart'; // Mantener si usas LatLng
import 'package:geolocator/geolocator.dart'; // Importa Geolocator
import 'package:supabase_flutter/supabase_flutter.dart'; // Importa Supabase!

// Reemplaza con tus credenciales de Supabase
const String SUPABASE_URL = 'https://kejyveugyyazahebedep.supabase.co';
const String SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imtlanl2ZXVneXlhemFoZWJlZGVwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTU2MjM3NTYsImV4cCI6MjA3MTE5OTc1Nn0.60ZrJAyfBbprCZUQyMGJNF-j7xnBg67uV1fmHJW-K7I';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa Supabase
  await Supabase.initialize(
    url: SUPABASE_URL,
    anonKey: SUPABASE_ANON_KEY,
  );

  runApp(const RideShareApp());
}

class RideShareApp extends StatelessWidget {
  const RideShareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mi App de Transporte',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
      ),
      debugShowCheckedModeBanner: false, // Esta línea oculta la etiqueta de "DEBUG"
      home: const HomeScreen(), // La aplicación inicia directamente en HomeScreen
    );
  }
}

// --- HomeScreen: Mapa Reemplazado por Imagen, Lógica de Ubicación se Mantiene ---
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // GoogleMapController ya no es necesario si el mapa no es interactivo
  // GoogleMapController? mapController; // Eliminado o comentado

  LatLng _currentPosition = const LatLng(0, 0); // Se mantiene para almacenar la ubicación
  bool _isLoadingLocation = true;
  String? _locationError;

  @override
  void initState() {
    super.initState();
    _determinePosition(); // Sigue intentando obtener la ubicación
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _locationError = 'Los servicios de ubicación están deshabilitados. Por favor, habilítalos.';
        _isLoadingLocation = false;
      });
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _locationError = 'Los permisos de ubicación fueron denegados.';
          _isLoadingLocation = false;
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _locationError = 'Los permisos de ubicación están permanentemente denegados. No se puede acceder a la ubicación.';
        _isLoadingLocation = false;
      });
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
        _isLoadingLocation = false;
        _locationError = null;
      });
      // No necesitamos mover la cámara si el mapa es estático
      // _moveCameraToCurrentLocation(); // Comentado o eliminado

      Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      ).listen((Position newPosition) {
        setState(() {
          _currentPosition = LatLng(newPosition.latitude, newPosition.longitude);
        });
        // No necesitamos mover la cámara si el mapa es estático
        // _moveCameraToCurrentLocation(); // Comentado o eliminado
      });
    } catch (e) {
      setState(() {
        _locationError = 'No se pudo obtener la ubicación: $e';
      });
    } finally {
      setState(() {
        _isLoadingLocation = false;
      });
    }
  }

  // La función _moveCameraToCurrentLocation ya no es relevante directamente para la imagen
  // void _moveCameraToCurrentLocation() { ... } // Eliminada o comentada

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi App de Transporte'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const UserProfileScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Sesión cerrada.')),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // --- CAMBIO AQUÍ: Reemplazo del GoogleMap por una imagen ---
          // Líneas ~115 a ~133 (GoogleMap original) han sido reemplazadas
          Image.network(
            // Puedes cambiar esta URL por otra imagen de mapa si lo deseas.
            // Es un placeholder.
            'https://upload.wikimedia.org/wikipedia/commons/4/40/El_cruce_de_las_bandas._Merida..jpg',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stackTrace) => Center(
              child: Text(
                'No se pudo cargar la imagen del mapa.\nError: $error',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          ),
          // Las condiciones de _isLoadingLocation y _locationError no afectan la imagen directamente,
          // pero el indicador de carga y el mensaje de error se mantendrán sobre la imagen
          // para informar sobre el estado de la obtención de la ubicación.
          if (_isLoadingLocation)
            const Center(child: CircularProgressIndicator()),
          if (_locationError != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _locationError!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _determinePosition,
                      child: const Text('Reintentar Ubicación'),
                    ),
                  ],
                ),
              ),
            ),
          // --- FIN DEL CAMBIO ---

          Positioned(
            top: MediaQuery.of(context).padding.top + 16.0,
            left: 16.0,
            right: 16.0,
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DestinationSearchScreen()),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: const [
                    Icon(Icons.search, color: Colors.grey),
                    SizedBox(width: 10.0),
                    Text(
                      '¿A dónde vas?',
                      style: TextStyle(fontSize: 16.0, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // --- CAMBIO AQUÍ: Botón de mi ubicación (muestra SnackBar) ---
          // Líneas ~180 a ~189 (FloatingActionButton) se han modificado
          if (!_isLoadingLocation && _locationError == null)
            Positioned(
              bottom: 120.0,
              right: 16.0,
              child: FloatingActionButton(
                onPressed: () {
                  // Muestra la ubicación actual en un SnackBar
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Ubicación actual: ${_currentPosition.latitude.toStringAsFixed(4)}, ${_currentPosition.longitude.toStringAsFixed(4)}')),
                  );
                },
                backgroundColor: Colors.white,
                mini: true,
                child: const Icon(Icons.my_location, color: Colors.black),
              ),
            ),
          // --- FIN DEL CAMBIO ---
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16.0),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.0),
                  topRight: Radius.circular(20.0),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey,
                    blurRadius: 10.0,
                    spreadRadius: 2.0,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sugerencias de Viaje',
                    style: TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10.0),
                  ListTile(
                    leading: const Icon(Icons.star, color: Colors.amber),
                    title: const Text('Guardados'),
                    subtitle: const Text('Lugares frecuentes y favoritos'),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SavedPlacesScreen(),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.work, color: Colors.blue),
                    title: const Text('Trabajo'),
                    subtitle: const Text('Calle Ejemplo 123'),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const WorkPlaceScreen(),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.home, color: Colors.green),
                    title: const Text('Casa'),
                    subtitle: const Text('Avenida Ficticia 456'),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HomePlaceScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Pantalla de Perfil de Usuario con Supabase ---
class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isLoading = true;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final User? user = Supabase.instance.client.auth.currentUser;
    String? userId;

    if (user != null) {
      userId = user.id;
    } else {
      userId = 'simulated_user_id_123'; // Para demo sin login
      _statusMessage = '¡Advertencia! No hay usuario logueado. Mostrando perfil de demostración.';
    }

    if (userId == null) {
      setState(() {
        _statusMessage = 'No se pudo obtener un ID de usuario.';
        _isLoading = false;
      });
      return;
    }

    try {
      final List<Map<String, dynamic>> response = await Supabase.instance.client
          .from('users')
          .select()
          .eq('id', userId)
          .limit(1);

      if (response.isNotEmpty) {
        final Map<String, dynamic> data = response.first;
        _nameController.text = data['name'] ?? '';
        _phoneController.text = data['phone'] ?? '';
      } else {
        await Supabase.instance.client.from('users').insert({
          'id': userId,
          'email': 'demo@example.com',
          'name': 'Usuario Demostración',
          'phone': '123-456-7890',
          'created_at': DateTime.now().toIso8601String(),
        });
        _nameController.text = 'Usuario Demostración';
        _phoneController.text = '123-456-7890';
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Error al cargar el perfil: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveUserProfile() async {
    final User? user = Supabase.instance.client.auth.currentUser;
    String? userId;

    if (user != null) {
      userId = user.id;
    } else {
      setState(() {
        _statusMessage = 'No puedes guardar cambios sin iniciar sesión en Supabase.';
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    try {
      await Supabase.instance.client.from('users').update({
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', userId);

      setState(() {
        _statusMessage = '¡Perfil actualizado con éxito!';
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Error al guardar el perfil: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: CircleAvatar(
                      radius: 60,
                      child: Icon(Icons.person, size: 80),
                    ),
                  ),
                  const SizedBox(height: 30),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Nombre',
                      prefixIcon: const Icon(Icons.person_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Número de Teléfono',
                      prefixIcon: const Icon(Icons.phone),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  if (_statusMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Text(
                        _statusMessage!,
                        style: TextStyle(
                            color: _statusMessage!.contains('éxito') ? Colors.green : (_statusMessage!.contains('Advertencia') ? Colors.orange : Colors.red),
                            fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  Center(
                    child: ElevatedButton(
                      onPressed: _saveUserProfile,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        'Guardar Cambios',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: TextButton(
                      onPressed: () async {
                        await Supabase.instance.client.auth.signOut();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Sesión cerrada (si habías iniciado).')),
                        );
                      },
                      child: const Text(
                        'Cerrar Sesión',
                        style: TextStyle(color: Colors.redAccent),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

// --- Clases de Simulación de Navegación y Opciones ---
class DestinationSearchScreen extends StatefulWidget {
  const DestinationSearchScreen({super.key});

  @override
  State<DestinationSearchScreen> createState() => _DestinationSearchScreenState();
}

class _DestinationSearchScreenState extends State<DestinationSearchScreen> {
  final TextEditingController _pickupController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('¿A dónde vas?'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _pickupController,
              decoration: InputDecoration(
                hintText: 'Ubicación actual',
                prefixIcon: const Icon(Icons.my_location),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
            ),
            const SizedBox(height: 16.0),
            TextField(
              controller: _destinationController,
              decoration: InputDecoration(
                hintText: 'Ingresa tu destino',
                prefixIcon: const Icon(Icons.location_on),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
              onSubmitted: (value) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => RideConfirmationScreen(
                      pickupLocation: _pickupController.text.isEmpty ? 'Ubicación actual' : _pickupController.text,
                      destination: value,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20.0),
            ElevatedButton(
              onPressed: () {
                if (_destinationController.text.isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RideConfirmationScreen(
                        pickupLocation: _pickupController.text.isEmpty ? 'Ubicación actual' : _pickupController.text,
                        destination: _destinationController.text,
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                'Buscar Viaje',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _destinationController.dispose();
    super.dispose();
  }
}

class RideConfirmationScreenDuplicate extends StatelessWidget {
  final String pickupLocation;
  final String destination;

  const RideConfirmationScreenDuplicate({
    super.key,
    required this.pickupLocation,
    required this.destination,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirmar Viaje'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detalles del Viaje',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.green),
                const SizedBox(width: 10),
                Expanded(
                      child: Text(
                        'Recogida: $pickupLocation',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.flag, color: Colors.red),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Destino: $destination',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                const Text(
                  'Opciones de Vehículo',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                VehicleOption(
                  icon: Icons.directions_car,
                  name: 'UberX',
                  price: '\$15.00',
                  description: 'Económico y cómodo',
                  onTap: () {
                    _showPaymentOptions(context, 'UberX', '\$15.00');
                  },
                ),
                const SizedBox(height: 10),
                VehicleOption(
                  icon: Icons.local_taxi,
                  name: 'Uber Comfort',
                  price: '\$25.00',
                  description: 'Viaje más espacioso',
                  onTap: () {
                    _showPaymentOptions(context, 'Uber Comfort', '\$25.00');
                  },
                ),
                const SizedBox(height: 10),
                VehicleOption(
                  icon: Icons.business_center,
                  name: 'Uber Black',
                  price: '\$40.00',
                  description: 'Lujo y estilo',
                  onTap: () {
                    _showPaymentOptions(context, 'Uber Black', '\$40.00');
                  },
                ),
                const Spacer(),
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      _showPaymentOptions(context, 'Viaje Seleccionado', 'Ver precio');
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
                      'Confirmar y Pagar',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }

      void _showPaymentOptions(BuildContext context, String rideType, String price) {
        showModalBottomSheet(
          context: context,
          builder: (BuildContext bc) {
            return Container(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'Confirmar $rideType',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Precio estimado: $price',
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 20),
                  ListTile(
                    leading: const Icon(Icons.credit_card),
                    title: const Text('Tarjeta de Crédito/Débito'),
                    onTap: () {
                      Navigator.pop(bc);
                      _showRideRequestedConfirmation(context);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.paypal),
                    title: const Text('PayPal'),
                    onTap: () {
                      Navigator.pop(bc);
                      _showRideRequestedConfirmation(context);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.money),
                    title: const Text('Efectivo'),
                    onTap: () {
                      Navigator.pop(bc);
                      _showRideRequestedConfirmation(context);
                    },
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(bc);
                    },
                    child: const Text('Cancelar'),
                  ),
                ],
              ),
            );
          },
        );
      }

      void _showRideRequestedConfirmation(BuildContext context) {
        showDialog(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              title: const Text('¡Viaje Solicitado!'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.check_circle_outline, color: Colors.green, size: 60),
                  SizedBox(height: 10),
                  Text(
                    'Tu viaje ha sido solicitado. Buscando un conductor...',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text('OK'),
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                ),
              ],
            );
          },
        );
      }
    }

    class VehicleOption extends StatelessWidget {
      final IconData icon;
      final String name;
      final String price;
      final String description;
      final VoidCallback onTap;

      const VehicleOption({
        super.key,
        required this.icon,
        required this.name,
        required this.price,
        required this.description,
        required this.onTap,
      });

      @override
      Widget build(BuildContext context) {
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Icon(icon, size: 40, color: Colors.blueAccent),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          description,
                          style: const TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    price,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        );
      }
    }

    // --- Pantalla de Lugares Guardados (SavedPlacesScreen) ---
    class SavedPlacesScreen extends StatefulWidget {
      const SavedPlacesScreen({super.key});

      @override
      State<SavedPlacesScreen> createState() => _SavedPlacesScreenState();
    }

    class _SavedPlacesScreenState extends State<SavedPlacesScreen> {
      List<Map<String, dynamic>> _savedPlaces = [];
      bool _isLoadingPlaces = true;
      String? _placesError;

      @override
      void initState() {
        super.initState();
        _loadSavedPlaces();
      }

      Future<void> _loadSavedPlaces() async {
        setState(() {
          _isLoadingPlaces = true;
          _placesError = null;
        });

        final User? user = Supabase.instance.client.auth.currentUser;
        String? userId;

        if (user != null) {
          userId = user.id;
        } else {
          _placesError = 'No se puede cargar/guardar lugares favoritos sin iniciar sesión. Por favor, regístrate o inicia sesión.';
          setState(() {
            _isLoadingPlaces = false;
          });
          return;
        }

        try {
          final List<Map<String, dynamic>> response = await Supabase.instance.client
              .from('user_saved_places')
              .select()
              .eq('user_id', userId)
              .order('created_at', ascending: false);

          setState(() {
            _savedPlaces = response;
          });
        } catch (e) {
          setState(() {
            _placesError = 'Error al cargar lugares guardados: $e';
          });
        } finally {
          setState(() {
            _isLoadingPlaces = false;
          });
        }
      }

      Future<void> _addPlace(String name, String address) async {
        final User? user = Supabase.instance.client.auth.currentUser;
        if (user == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Necesitas iniciar sesión para añadir lugares.')),
          );
          return;
        }

        setState(() {
          _isLoadingPlaces = true;
        });

        try {
          final Map<String, dynamic> newPlace = {
            'user_id': user.id,
            'name': name,
            'address': address,
            'latitude': _currentPositionForSavedPlaces?.latitude ?? 0.0, // Usar ubicación actual si disponible
            'longitude': _currentPositionForSavedPlaces?.longitude ?? 0.0, // Usar ubicación actual si disponible
            'icon_name': 'location_on',
            'created_at': DateTime.now().toIso8601String(),
          };

          await Supabase.instance.client.from('user_saved_places').insert(newPlace);
          await _loadSavedPlaces();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Lugar añadido con éxito.')),
          );
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al añadir lugar: $e')),
          );
        } finally {
          setState(() {
            _isLoadingPlaces = false;
          });
        }
      }

      Future<void> _deletePlace(String placeId) async {
        final User? user = Supabase.instance.client.auth.currentUser;
        if (user == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Necesitas iniciar sesión para eliminar lugares.')),
          );
          return;
        }

        setState(() {
          _isLoadingPlaces = true;
        });

        try {
          await Supabase.instance.client
              .from('user_saved_places')
              .delete()
              .eq('id', placeId)
              .eq('user_id', user.id);

          await _loadSavedPlaces();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Lugar eliminado con éxito.')),
          );
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al eliminar lugar: $e')),
          );
        } finally {
          setState(() {
            _isLoadingPlaces = false;
          });
        }
      }

      IconData _getIconData(String iconName) {
        switch (iconName) {
          case 'home':
            return Icons.home;
          case 'work':
            return Icons.work;
          case 'restaurant':
            return Icons.restaurant;
          case 'fitness_center':
            return Icons.fitness_center;
          default:
            return Icons.location_on;
        }
      }

      // Variable para almacenar la última ubicación conocida para SavedPlacesScreen
      // Necesitarás una forma de pasar esta información desde HomeScreen si quieres usarla.
      // Por simplicidad, aquí se declara pero su actualización real dependería de la arquitectura.
      LatLng? _currentPositionForSavedPlaces;


      @override
      Widget build(BuildContext context) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Lugares Guardados'),
            actions: [
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (BuildContext dialogContext) {
                      return AddPlaceDialog(onAdd: _addPlace);
                    },
                  );
                },
              ),
            ],
          ),
          body: _isLoadingPlaces
              ? const Center(child: CircularProgressIndicator())
              : _placesError != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _placesError!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.red, fontSize: 16),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: _loadSavedPlaces,
                              child: const Text('Reintentar Carga'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : _savedPlaces.isEmpty
                      ? const Center(
                          child: Text(
                            'Aún no tienes lugares guardados. ¡Añade uno!',
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          itemCount: _savedPlaces.length,
                          itemBuilder: (context, index) {
                            final place = _savedPlaces[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              child: ListTile(
                                leading: Icon(_getIconData(place['icon_name'] ?? 'location_on'), color: Colors.blueAccent),
                                title: Text(
                                  place['name']!,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(place['address']!),
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Seleccionado: ${place['name']}')),
                                  );
                                },
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deletePlace(place['id']!),
                                ),
                              ),
                            );
                          },
                        ),
        );
      }
    }

    // --- Diálogo para Añadir Lugar ---
    class AddPlaceDialog extends StatefulWidget {
      final Function(String name, String address) onAdd;

      const AddPlaceDialog({super.key, required this.onAdd});

      @override
      State<AddPlaceDialog> createState() => _AddPlaceDialogState();
    }

    class _AddPlaceDialogState extends State<AddPlaceDialog> {
      final _nameController = TextEditingController();
      final _addressController = TextEditingController();

      @override
      void dispose() {
        _nameController.dispose();
        _addressController.dispose();
        super.dispose();
      }

      @override
      Widget build(BuildContext context) {
        return AlertDialog(
          title: const Text('Añadir Lugar Favorito'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nombre del Lugar (ej. Tienda)'),
              ),
              TextField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Dirección'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                if (_nameController.text.isNotEmpty && _addressController.text.isNotEmpty) {
                  widget.onAdd(_nameController.text, _addressController.text);
                  Navigator.of(context).pop();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Por favor, ingresa nombre y dirección.')),
                  );
                }
              },
              child: const Text('Añadir'),
            ),
          ],
        );
      }
    }

    // --- Pantalla para Trabajo (WorkPlaceScreen) ---
    class WorkPlaceScreen extends StatelessWidget {
      const WorkPlaceScreen({super.key});

      @override
      Widget build(BuildContext context) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Mi Lugar de Trabajo'),
          ),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.work, size: 80, color: Colors.blue),
                  const SizedBox(height: 20),
                  const Text(
                    'Este es tu lugar de trabajo preestablecido.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Dirección: Calle Ejemplo 123, Distrito Central',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Usando Trabajo como destino')),
                      );
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text('Usar esta dirección', style: TextStyle(fontSize: 16)),
                  ),
                ],
              ),
            ),
          ),
        );
      }
    }

    // --- Pantalla para Casa (HomePlaceScreen) ---
    class HomePlaceScreen extends StatelessWidget {
      const HomePlaceScreen({super.key});

      @override
      Widget build(BuildContext context) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Mi Casa'),
          ),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.home, size: 80, color: Colors.green),
                  const SizedBox(height: 20),
                  const Text(
                    'Este es tu lugar de casa preestablecido.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Dirección: Avenida Ficticia 456, Ciudad Ficticia',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Usando Casa como destino')),
                      );
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text('Usar esta dirección', style: TextStyle(fontSize: 16)),
                  ),
                ],
              ),
            ),
          ),
        );
      }
    }

    // --- Clases de Simulación de Navegación y Opciones (sin cambios) ---
    // Duplicate DestinationSearchScreen removed to resolve name conflict.

    class RideConfirmationScreen extends StatelessWidget {
      final String pickupLocation;
      final String destination;

      const RideConfirmationScreen({
        super.key,
        required this.pickupLocation,
        required this.destination,
      });

      @override
      Widget build(BuildContext context) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Confirmar Viaje'),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Detalles del Viaje',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.green),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Recogida: $pickupLocation',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.flag, color: Colors.red),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Destino: $destination',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                const Text(
                  'Opciones de Vehículo',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                VehicleOption(
                  icon: Icons.directions_car,
                  name: 'UberX',
                  price: '\$15.00',
                  description: 'Económico y cómodo',
                  onTap: () {
                    _showPaymentOptions(context, 'UberX', '\$15.00');
                  },
                ),
                const SizedBox(height: 10),
                VehicleOption(
                  icon: Icons.local_taxi,
                  name: 'Uber Comfort',
                  price: '\$25.00',
                  description: 'Viaje más espacioso',
                  onTap: () {
                    _showPaymentOptions(context, 'Uber Comfort', '\$25.00');
                  },
                ),
                const SizedBox(height: 10),
                VehicleOption(
                  icon: Icons.business_center,
                  name: 'Uber Black',
                  price: '\$40.00',
                  description: 'Lujo y estilo',
                  onTap: () {
                    _showPaymentOptions(context, 'Uber Black', '\$40.00');
                  },
                ),
                const Spacer(),
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      _showPaymentOptions(context, 'Viaje Seleccionado', 'Ver precio');
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
                      'Confirmar y Pagar',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }

      void _showPaymentOptions(BuildContext context, String rideType, String price) {
        showModalBottomSheet(
          context: context,
          builder: (BuildContext bc) {
            return Container(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'Confirmar $rideType',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Precio estimado: $price',
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 20),
                  ListTile(
                    leading: const Icon(Icons.credit_card),
                    title: const Text('Tarjeta de Crédito/Débito'),
                    onTap: () {
                      Navigator.pop(bc);
                      _showRideRequestedConfirmation(context);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.paypal),
                    title: const Text('PayPal'),
                    onTap: () {
                      Navigator.pop(bc);
                      _showRideRequestedConfirmation(context);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.money),
                    title: const Text('Efectivo'),
                    onTap: () {
                      Navigator.pop(bc);
                      _showRideRequestedConfirmation(context);
                    },
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(bc);
                    },
                    child: const Text('Cancelar'),
                  ),
                ],
              ),
            );
          },
        );
      }

      void _showRideRequestedConfirmation(BuildContext context) {
        showDialog(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              title: const Text('¡Viaje Solicitado!'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.check_circle_outline, color: Colors.green, size: 60),
                  SizedBox(height: 10),
                  Text(
                    'Tu viaje ha sido solicitado. Buscando un conductor...',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text('OK'),
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                ),
              ],
            );
          },
        );
      }
    }

    class VehicleOption extends StatelessWidget {
      final IconData icon;
      final String name;
      final String price;
      final String description;
      final VoidCallback onTap;

      const VehicleOption({
        super.key,
        required this.icon,
        required this.name,
        required this.price,
        required this.description,
        required this.onTap,
      });

      @override
      Widget build(BuildContext context) {
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Icon(icon, size: 40, color: Colors.blueAccent),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          description,
                          style: const TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    price,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        );
      }
    }
