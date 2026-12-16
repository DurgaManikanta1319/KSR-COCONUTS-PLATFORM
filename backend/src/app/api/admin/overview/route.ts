import { NextResponse } from 'next/server';
import { getAdminSession } from '@/lib/auth';
import { connectToDatabase, isMongoConfigured } from '@/lib/mongodb';
import { getSyncVersion } from '@/lib/site-sync';
import { Product } from '@/models/Product';
import { DeliveryZone } from '@/models/DeliveryZone';
import { GalleryItem } from '@/models/GalleryItem';
import { Review } from '@/models/Review';
import { FAQ } from '@/models/FAQ';
import { Inquiry } from '@/models/Inquiry';
import { PaymentOrder } from '@/models/PaymentOrder';
import { Invoice } from '@/models/Invoice';
import { Order } from '@/models/Order';
import { Customer } from '@/models/Customer';
import { AuditLog } from '@/models/AuditLog';

export async function GET() {
  const session = await getAdminSession();
  if (!session) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
  }

  if (!isMongoConfigured()) {
    return NextResponse.json({
      mongoConfigured: false,
      counts: null,
      salesOverview: null,
      lowStockProducts: [],
      recentActivities: [],
      syncVersion: getSyncVersion(),
    });
  }

  try {
    await connectToDatabase();
    const now = new Date();
    const startOfToday = new Date(
      Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate(), 0, 0, 0, 0)
    );

    const [
      products,
      delivery,
      gallery,
      reviews,
      faqs,
      inquiries,
      newInquiries,
      pendingPayments,
      invoices,
      totalCustomers,
      pendingOrders,
      completedOrders,
      todayOrderAgg,
      todayPaymentAgg,
      totalRevenueAgg,
      lowStockProducts,
      recentActivities,
    ] = await Promise.all([
      Product.countDocuments(),
      DeliveryZone.countDocuments(),
      GalleryItem.countDocuments(),
      Review.countDocuments(),
      FAQ.countDocuments(),
      Inquiry.countDocuments(),
      Inquiry.countDocuments({ status: 'new' }),
      PaymentOrder.countDocuments({ status: 'pending_verification' }),
      Invoice.countDocuments(),
      Customer.countDocuments(),
      Order.countDocuments({ status: { $in: ['pending', 'confirmed', 'processing', 'dispatched'] } }),
      Order.countDocuments({ status: 'completed' }),
      Order.aggregate([
        { $match: { createdAt: { $gte: startOfToday }, status: { $ne: 'cancelled' } } },
        { $group: { _id: null, count: { $sum: 1 }, revenue: { $sum: { $ifNull: ['$totalAmount', 0] } } } },
      ]),
      PaymentOrder.aggregate([
        { $match: { createdAt: { $gte: startOfToday }, status: 'verified' } },
        { $group: { _id: null, count: { $sum: 1 }, revenue: { $sum: { $ifNull: ['$totalAmount', 0] } } } },
      ]),
      PaymentOrder.aggregate([
        { $match: { status: 'verified' } },
        { $group: { _id: null, revenue: { $sum: { $ifNull: ['$totalAmount', 0] } } } },
      ]),
      Product.find({ $expr: { $lte: ['$stockQty', '$lowStockThreshold'] } })
        .select('slug title stockQty lowStockThreshold stock')
        .limit(6)
        .lean(),
      AuditLog.find().sort({ createdAt: -1 }).limit(8).lean(),
    ]);

    const todayOrders = (todayOrderAgg[0]?.count || 0) + (todayPaymentAgg[0]?.count || 0);
    const todayRevenue = (todayOrderAgg[0]?.revenue || 0) + (todayPaymentAgg[0]?.revenue || 0);
    const totalRevenue = totalRevenueAgg[0]?.revenue || 0;

    return NextResponse.json({
      mongoConfigured: true,
      syncVersion: getSyncVersion(),
      counts: {
        products,
        delivery,
        gallery,
        reviews,
        faqs,
        inquiries,
        newInquiries,
        pendingPayments,
        invoices,
        totalCustomers,
        pendingOrders: pendingOrders + pendingPayments,
        completedOrders,
        lowStockCount: lowStockProducts.length,
      },
      salesOverview: {
        todayOrders,
        todayRevenue,
        totalRevenue,
      },
      lowStockProducts,
      recentActivities,
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to load overview';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}
