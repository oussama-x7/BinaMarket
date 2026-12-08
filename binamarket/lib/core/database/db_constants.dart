abstract final class DbTables {
  static const wilayas = 'wilayas';
  static const communes = 'communes';
  static const users = 'users';
  static const suppliers = 'suppliers';
  static const professionals = 'professionals';
  static const storeProducts = 'store_products';
  static const projects = 'projects';
  static const projectPhases = 'project_phases';
  static const projectExpenses = 'project_expenses';
  static const calculatorEstimates = 'calculator_estimates';
  static const calculatorMaterialItems = 'calculator_material_items';
  static const orders = 'orders';
  static const orderItems = 'order_items';
  static const premiumRequests = 'premium_requests';
  static const notifications = 'notifications';
}

abstract final class WilayaCols {
  static const code = 'code';
  static const name = 'name';
  static const region = 'region';
  static const lat = 'lat';
  static const lng = 'lng';
  static const deliveryAvailable = 'delivery_available';
  static const deliveryFee = 'delivery_fee';
  static const remoteId = 'remote_id';
}

abstract final class CommuneCols {
  static const id = 'id';
  static const wilayaCode = 'wilaya_code';
  static const name = 'name';
  static const arName = 'ar_name';
  static const postCode = 'post_code';
  static const latitude = 'latitude';
  static const longitude = 'longitude';
}

abstract final class UserCols {
  static const id = 'id';
  static const remoteId = 'remote_id';
  static const name = 'name';
  static const email = 'email';
  static const phone = 'phone';
  static const wilayaCode = 'wilaya_code';
  static const communeId = 'commune_id';
  static const address = 'address';
  static const profileImagePath = 'profile_image_path';
  static const createdAt = 'created_at';
}

abstract final class SupplierCols {
  static const id = 'id';
  static const remoteId = 'remote_id';
  static const name = 'name';
  static const wilayaCode = 'wilaya_code';
  static const phone = 'phone';
  static const rating = 'rating';
  static const isVerified = 'is_verified';
  static const createdAt = 'created_at';
}

abstract final class ProfessionalCols {
  static const id = 'id';
  static const remoteId = 'remote_id';
  static const name = 'name';
  static const specialty = 'specialty';
  static const wilayaCode = 'wilaya_code';
  static const bio = 'bio';
  static const rating = 'rating';
  static const photoUrl = 'photo_url';
  static const createdAt = 'created_at';
}

abstract final class StoreProductCols {
  static const id = 'id';
  static const remoteId = 'remote_id';
  static const name = 'name';
  static const category = 'category';
  static const unit = 'unit';
  static const price = 'price';
  static const stock = 'stock';
  static const imageUrl = 'image_url';
  static const specBadge = 'spec_badge';
  static const normBadge = 'norm_badge';
  static const updatedLabel = 'updated_label';
  static const deliveryLabel = 'delivery_label';
  static const hasDelivery = 'has_delivery';
  static const supplierId = 'supplier_id';
}

abstract final class ProjectCols {
  static const id = 'id';
  static const remoteId = 'remote_id';
  static const synced = 'synced';
  static const userId = 'user_id';
  static const name = 'name';
  static const buildingType = 'building_type';
  static const landAreaM2 = 'land_area_m2';
  static const totalBudget = 'total_budget';
  static const wilayaCode = 'wilaya_code';
  static const status = 'status';
  static const createdAt = 'created_at';
}

abstract final class ProjectPhaseCols {
  static const id = 'id';
  static const remoteId = 'remote_id';
  static const synced = 'synced';
  static const projectId = 'project_id';
  static const name = 'name';
  static const orderIndex = 'order_index';
  static const allocatedBudget = 'allocated_budget';
  static const status = 'status';
  static const progressPercent = 'progress_percent';
}

abstract final class ProjectExpenseCols {
  static const id = 'id';
  static const remoteId = 'remote_id';
  static const synced = 'synced';
  static const projectId = 'project_id';
  static const phaseId = 'phase_id';
  static const amount = 'amount';
  static const description = 'description';
  static const expenseDate = 'expense_date';
}

abstract final class CalculatorEstimateCols {
  static const id = 'id';
  static const remoteId = 'remote_id';
  static const synced = 'synced';
  static const projectId = 'project_id';
  static const title = 'title';
  static const buildingType = 'building_type';
  static const areaM2 = 'area_m2';
  static const levelIndex = 'level_index';
  static const lossPercent = 'loss_percent';
  static const createdAt = 'created_at';
}

abstract final class CalculatorMaterialItemCols {
  static const id = 'id';
  static const remoteId = 'remote_id';
  static const synced = 'synced';
  static const estimateId = 'estimate_id';
  static const materialName = 'material_name';
  static const quantity = 'quantity';
  static const unit = 'unit';
  static const productId = 'product_id';
}

abstract final class OrderCols {
  static const id = 'id';
  static const remoteId = 'remote_id';
  static const synced = 'synced';
  static const projectId = 'project_id';
  static const status = 'status';
  static const wilayaCode = 'wilaya_code';
  static const communeId = 'commune_id';
  static const address = 'address';
  static const deliveryMethod = 'delivery_method';
  static const paymentMethod = 'payment_method';
  static const deliveryFee = 'delivery_fee';
  static const total = 'total';
  static const createdAt = 'created_at';
}

abstract final class OrderItemCols {
  static const id = 'id';
  static const remoteId = 'remote_id';
  static const synced = 'synced';
  static const orderId = 'order_id';
  static const productId = 'product_id';
  static const quantity = 'quantity';
  static const unitPrice = 'unit_price';
}

abstract final class PremiumRequestCols {
  static const id = 'id';
  static const remoteId = 'remote_id';
  static const synced = 'synced';
  static const userId = 'user_id';
  static const projectId = 'project_id';
  static const professionalId = 'professional_id';
  static const serviceType = 'service_type';
  static const status = 'status';
  static const message = 'message';
  static const price = 'price';
  static const attachmentPath = 'attachment_path';
  static const createdAt = 'created_at';
}

abstract final class NotificationCols {
  static const id = 'id';
  static const userId = 'user_id';
  static const title = 'title';
  static const body = 'body';
  static const type = 'type';
  static const isRead = 'is_read';
  static const createdAt = 'created_at';
}

abstract final class NotificationTypes {
  static const experts = 'experts';
  static const site = 'site';
  static const quotesOrders = 'quotes_orders';
}
