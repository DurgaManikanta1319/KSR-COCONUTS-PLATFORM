import type { Metadata } from 'next';
import Link from 'next/link';
import { SubpageLayout } from '@/components/SubpageLayout';
import {
  Award,
  CheckCircle2,
  Compass,
  Leaf,
  MapPin,
  Package,
  ShieldCheck,
  Sprout,
  Truck,
  ArrowRight,
  Phone,
} from 'lucide-react';

export const metadata: Metadata = {
  title: 'About Us | KSR Coconuts — Ethakota, East Godavari',
  description:
    'Learn about KSR Coconuts: our 25+ year family farming background in Ethakota, East Godavari, our journey, strict quality standards, products, service areas, and commitment.',
  alternates: {
    canonical: '/about',
  },
};

const JOURNEY_MILESTONES = [
  {
    year: '1999',
    title: 'Rooted in Ethakota’s Godavari Basin',
    desc: 'Started as a family-run coconut grove in Ethakota, East Godavari, cultivating naturally sweet, mineral-rich coconuts along the fertile river delta.',
  },
  {
    year: '2008',
    title: 'Expanding Orchards & Farmer Partnerships',
    desc: 'Grew our cultivation network to partner with local Godavari delta growers, establishing fair farm-gate pricing and natural organic soil care.',
  },
  {
    year: '2016',
    title: 'Wholesale Grading & Pan-India Dispatch',
    desc: 'Set up dedicated sorting, grading, and bulk loading operations to supply supermarkets, juice chains, temples, and oil mills across Andhra Pradesh, Telangana, and major Indian markets.',
  },
  {
    year: '2024–Present',
    title: 'Digital Ordering & Direct Farm-to-Door App',
    desc: 'Launched KSR Coconuts online and mobile ordering so both retail households and B2B wholesale buyers can order fresh daily harvests with transparent pricing.',
  },
];

const QUALITY_STANDARDS = [
  {
    title: '100% Chemical-Free Orchards',
    desc: 'Grown in alluvial Godavari soil using natural compost, coco-peat, and sustainable irrigation—free from artificial sweeteners or harmful chemical ripening.',
  },
  {
    title: 'Hand-Graded Daily Harvest',
    desc: 'Every tender coconut, mature nut, and copra batch is manually inspected for weight, water volume, shell integrity, and natural sweetness before dispatch.',
  },
  {
    title: 'Same-Day Cut & Dispatch',
    desc: 'Retail and local orders are harvested fresh on order day, preserving peak electrolyte nutrition and natural taste without long cold-storage delays.',
  },
  {
    title: 'Hygienic Processing & Packaging',
    desc: 'Cold-pressed coconut oil and bottled coconut water are processed in clean, food-grade conditions with strict batch traceability.',
  },
];

const PRODUCT_HIGHLIGHTS = [
  { name: 'Fresh Tender Coconuts', desc: 'Sweet, high-water-volume green coconuts harvested daily.' },
  { name: 'Mature & Puja Coconuts', desc: 'Thick-kernel mature coconuts ideal for cooking, temples, and rituals.' },
  { name: 'Pure Coconut Water', desc: 'Naturally refreshing, unpasteurized farm-fresh hydration.' },
  { name: 'Dry Coconut & Milling Copra', desc: 'Sun-dried, oil-rich copra graded for traditional oil mills and food processors.' },
  { name: 'Cold-Pressed Coconut Oil', desc: 'Wood-pressed, unrefined virgin coconut oil with zero additives.' },
  { name: 'Husk, Shell, Leaves & Bulk Loads', desc: 'Eco-friendly agricultural byproducts and full-truckload wholesale supply.' },
];

const SERVICE_AREAS = [
  {
    region: 'Local Same-Day Delivery',
    areas: 'Ethakota, Ravulapalem, Kothapeta, Amalapuram, Rajahmundry, Mandapeta & East Godavari',
  },
  {
    region: 'Regional Express Supply',
    areas: 'Kakinada, Vijayawada, Visakhapatnam, Eluru, Guntur, Hyderabad & across AP / Telangana',
  },
  {
    region: 'Pan-India Wholesale Logistics',
    areas: 'Bulk truckloads & mandi dispatches to Bengaluru, Chennai, Pune, Mumbai, and Delhi NCR',
  },
];

export default function AboutPage() {
  return (
    <SubpageLayout>
      {/* Hero Banner */}
      <section className="bg-[#1B5E20] text-white py-16 sm:py-20 border-b border-[#C89B3C]/30">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 grid grid-cols-1 lg:grid-cols-12 gap-10 items-center">
          <div className="lg:col-span-7 space-y-5">
            <div className="inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-white/10 border border-[#C89B3C]/40 text-[#E5C16C] text-xs font-bold uppercase tracking-wider">
              <Sprout className="w-3.5 h-3.5" />
              <span>About KSR Coconuts</span>
            </div>
            <h1 className="text-3xl sm:text-4xl lg:text-5xl font-bold tracking-tight leading-tight">
              Pure Godavari Harvests, Grown with Integrity Since 1999
            </h1>
            <p className="text-base sm:text-lg text-emerald-100/90 leading-relaxed max-w-2xl">
              Based in Ethakota, East Godavari, KSR Coconuts is a family-rooted agricultural enterprise dedicated to delivering naturally sweet, chemical-free coconuts and coconut products directly from our orchards to homes and businesses across India.
            </p>
            <div className="flex flex-wrap gap-3 pt-2">
              <Link
                href="/contact"
                className="inline-flex items-center gap-2 px-6 py-3 rounded-full bg-[#C89B3C] hover:bg-[#b5892e] text-[#111111] font-bold text-sm shadow-sm transition-colors"
              >
                <span>Connect With Our Team</span>
                <ArrowRight className="w-4 h-4" />
              </Link>
              <a
                href="tel:+919989152333"
                className="inline-flex items-center gap-2 px-6 py-3 rounded-full bg-white/10 hover:bg-white/20 text-white font-semibold text-sm border border-white/20 transition-colors"
              >
                <Phone className="w-4 h-4" />
                <span>+91 99891 52333</span>
              </a>
            </div>
          </div>

          <div className="lg:col-span-5">
            <div className="relative rounded-3xl overflow-hidden shadow-xl border-2 border-[#C89B3C]/40 aspect-[4/3]">
              <img
                src="/farm_orchard_new.webp"
                alt="KSR Coconuts orchard in Ethakota, East Godavari"
                className="w-full h-full object-cover"
              />
            </div>
          </div>
        </div>
      </section>

      {/* Business Background & Founder */}
      <section className="py-16 sm:py-20">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 grid grid-cols-1 lg:grid-cols-12 gap-12 items-center">
          <div className="lg:col-span-5">
            <div className="rounded-3xl overflow-hidden shadow-md border border-card-border bg-cream p-3">
              <img
                src="/ksr_founder.png"
                alt="KSR Coconuts Founder — Bondala Srinu"
                className="w-full h-auto rounded-2xl object-cover"
              />
            </div>
          </div>
          <div className="lg:col-span-7 space-y-5">
            <span className="inline-block text-xs font-bold uppercase tracking-widest text-[#1B5E20] dark:text-primary-light bg-cream px-3.5 py-1.5 rounded-full border border-[#C89B3C]/30">
              Business Background
            </span>
            <h2 className="text-3xl sm:text-4xl font-bold text-text-base">
              From a Local Godavari Grove to a Trusted Regional Supplier
            </h2>
            <p className="text-neutral-700 dark:text-neutral-300 leading-relaxed">
              Ethakota lies in the Konaseema–East Godavari coconut belt, where mineral-rich river silt and coastal breezes produce coconuts renowned across India for their high water sweetness and thick kernel. Founded by the KSR family (Bondala Srinu), KSR Coconuts began with a straightforward goal: eliminate unnecessary middlemen so customers receive truly fresh farm produce while local farmers receive fair value.
            </p>
            <p className="text-neutral-700 dark:text-neutral-300 leading-relaxed">
              Today, we operate both direct-to-consumer deliveries and high-volume B2B wholesale dispatches, serving households, retail fruit vendors, temples, catering businesses, and cold-pressed oil units with consistent grading and reliable logistics.
            </p>
            <div className="grid grid-cols-3 gap-4 pt-4">
              <div className="bg-cream rounded-2xl p-4 border border-[#C89B3C]/25">
                <div className="text-2xl font-extrabold text-[#1B5E20] dark:text-primary-light">25+</div>
                <div className="text-xs font-semibold text-neutral-600 dark:text-neutral-400 mt-1">Years of Farming</div>
              </div>
              <div className="bg-cream rounded-2xl p-4 border border-[#C89B3C]/25">
                <div className="text-2xl font-extrabold text-[#1B5E20] dark:text-primary-light">4,500+</div>
                <div className="text-xs font-semibold text-neutral-600 dark:text-neutral-400 mt-1">Orchard Trees</div>
              </div>
              <div className="bg-cream rounded-2xl p-4 border border-[#C89B3C]/25">
                <div className="text-2xl font-extrabold text-[#1B5E20] dark:text-primary-light">100%</div>
                <div className="text-xs font-semibold text-neutral-600 dark:text-neutral-400 mt-1">Farm-Direct Supply</div>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Our Journey */}
      <section className="py-16 sm:py-20 bg-cream-soft border-y border-card-border">
        <div className="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="text-center max-w-2xl mx-auto mb-12">
            <span className="inline-block text-xs font-bold uppercase tracking-widest text-[#1B5E20] dark:text-primary-light bg-card-bg px-3.5 py-1.5 rounded-full border border-[#C89B3C]/30 mb-3">
              Our Journey
            </span>
            <h2 className="text-3xl sm:text-4xl font-bold text-text-base">
              25+ Years of Growth & Trust
            </h2>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            {JOURNEY_MILESTONES.map((item) => (
              <div
                key={item.year}
                className="bg-card-bg border border-card-border rounded-2xl p-6 shadow-sm"
              >
                <span className="inline-block px-3 py-1 rounded-full bg-[#1B5E20] text-[#E5C16C] text-xs font-bold mb-3">
                  {item.year}
                </span>
                <h3 className="text-lg font-bold text-text-base mb-2">{item.title}</h3>
                <p className="text-sm text-neutral-600 dark:text-neutral-400 leading-relaxed">
                  {item.desc}
                </p>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* Quality Standards */}
      <section className="py-16 sm:py-20">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 grid grid-cols-1 lg:grid-cols-12 gap-12 items-center">
          <div className="lg:col-span-7 space-y-6">
            <span className="inline-block text-xs font-bold uppercase tracking-widest text-[#1B5E20] dark:text-primary-light bg-cream px-3.5 py-1.5 rounded-full border border-[#C89B3C]/30">
              Quality Standards
            </span>
            <h2 className="text-3xl sm:text-4xl font-bold text-text-base">
              Uncompromising Freshness in Every Batch
            </h2>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-5">
              {QUALITY_STANDARDS.map((q) => (
                <div
                  key={q.title}
                  className="bg-card-bg border border-card-border rounded-2xl p-5 shadow-sm"
                >
                  <div className="w-9 h-9 rounded-xl bg-cream flex items-center justify-center text-[#1B5E20] dark:text-[#E5C16C] mb-3 border border-[#C89B3C]/25">
                    <CheckCircle2 className="w-5 h-5" />
                  </div>
                  <h3 className="text-base font-bold text-text-base mb-1.5">{q.title}</h3>
                  <p className="text-xs sm:text-sm text-neutral-600 dark:text-neutral-400 leading-relaxed">
                    {q.desc}
                  </p>
                </div>
              ))}
            </div>
          </div>

          <div className="lg:col-span-5 space-y-4">
            <div className="rounded-3xl overflow-hidden shadow-md border border-card-border aspect-[4/3]">
              <img
                src="/fresh_tender_coconut.png"
                alt="Freshly harvested tender coconuts from KSR Coconuts"
                className="w-full h-full object-cover"
              />
            </div>
            <div className="rounded-3xl overflow-hidden shadow-md border border-card-border aspect-[16/9]">
              <img
                src="/wholesale_basket_new.png"
                alt="Hand-graded wholesale coconut baskets ready for dispatch"
                className="w-full h-full object-cover"
              />
            </div>
          </div>
        </div>
      </section>

      {/* Our Products & Service Areas */}
      <section className="py-16 sm:py-20 bg-cream-soft border-y border-card-border">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 grid grid-cols-1 lg:grid-cols-2 gap-12">
          {/* Our Products */}
          <div className="bg-card-bg border border-card-border rounded-3xl p-8 shadow-sm">
            <div className="flex items-center gap-3 mb-6">
              <div className="w-10 h-10 rounded-xl bg-[#1B5E20] text-[#E5C16C] flex items-center justify-center">
                <Package className="w-5 h-5" />
              </div>
              <div>
                <span className="text-xs font-bold uppercase tracking-widest text-[#C89B3C]">
                  What We Offer
                </span>
                <h2 className="text-2xl font-bold text-text-base">Our Products</h2>
              </div>
            </div>
            <div className="space-y-4">
              {PRODUCT_HIGHLIGHTS.map((prod) => (
                <div key={prod.name} className="pb-3 border-b border-card-border last:border-0 last:pb-0">
                  <h3 className="text-sm sm:text-base font-bold text-[#1B5E20] dark:text-primary-light">
                    {prod.name}
                  </h3>
                  <p className="text-xs sm:text-sm text-neutral-600 dark:text-neutral-400 mt-0.5">
                    {prod.desc}
                  </p>
                </div>
              ))}
            </div>
            <div className="mt-6">
              <Link
                href="/#products"
                className="inline-flex items-center gap-2 text-sm font-bold text-[#1B5E20] dark:text-primary-light hover:underline"
              >
                <span>Browse Full Product Catalog</span>
                <ArrowRight className="w-4 h-4" />
              </Link>
            </div>
          </div>

          {/* Service Areas */}
          <div className="bg-card-bg border border-card-border rounded-3xl p-8 shadow-sm flex flex-col justify-between">
            <div>
              <div className="flex items-center gap-3 mb-6">
                <div className="w-10 h-10 rounded-xl bg-[#1B5E20] text-[#E5C16C] flex items-center justify-center">
                  <Truck className="w-5 h-5" />
                </div>
                <div>
                  <span className="text-xs font-bold uppercase tracking-widest text-[#C89B3C]">
                    Where We Deliver
                  </span>
                  <h2 className="text-2xl font-bold text-text-base">Service Areas</h2>
                </div>
              </div>
              <div className="space-y-5">
                {SERVICE_AREAS.map((area) => (
                  <div key={area.region} className="bg-cream rounded-2xl p-4 border border-[#C89B3C]/20">
                    <div className="flex items-center gap-2 text-sm font-bold text-[#1B5E20] dark:text-primary-light mb-1">
                      <MapPin className="w-4 h-4 text-[#C89B3C]" />
                      <span>{area.region}</span>
                    </div>
                    <p className="text-xs sm:text-sm text-neutral-700 dark:text-neutral-300 leading-relaxed">
                      {area.areas}
                    </p>
                  </div>
                ))}
              </div>
            </div>
            <div className="mt-6">
              <Link
                href="/shipping-policy"
                className="inline-flex items-center gap-2 text-sm font-bold text-[#1B5E20] dark:text-primary-light hover:underline"
              >
                <span>Read Shipping & Delivery Policy</span>
                <ArrowRight className="w-4 h-4" />
              </Link>
            </div>
          </div>
        </div>
      </section>

      {/* Business Commitment */}
      <section className="py-16 sm:py-20">
        <div className="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="bg-[#1B5E20] text-white rounded-3xl p-8 sm:p-12 shadow-lg border border-[#C89B3C]/30 text-center space-y-5">
            <div className="inline-flex items-center justify-center w-12 h-12 rounded-2xl bg-white/10 text-[#E5C16C] mx-auto">
              <ShieldCheck className="w-6 h-6" />
            </div>
            <span className="block text-xs font-bold uppercase tracking-widest text-[#E5C16C]">
              Our Business Commitment
            </span>
            <h2 className="text-2xl sm:text-3xl font-bold">
              Honest Pricing, Verified Quality & Customer-First Support
            </h2>
            <p className="text-sm sm:text-base text-emerald-100/90 max-w-2xl mx-auto leading-relaxed">
              Whether you are ordering 10 tender coconuts for your family or 10,000 coconuts for your distribution network, KSR Coconuts stands behind every harvest. We commit to transparent weights, fair market rates, prompt customer support, and hassle-free resolution if any batch falls short of expectations.
            </p>
            <div className="pt-2 flex flex-wrap justify-center gap-4">
              <Link
                href="/contact"
                className="inline-flex items-center gap-2 px-6 py-3 rounded-full bg-[#C89B3C] hover:bg-[#b5892e] text-[#111111] font-bold text-sm transition-colors"
              >
                <span>Contact Us</span>
                <ArrowRight className="w-4 h-4" />
              </Link>
              <Link
                href="/privacy-policy"
                className="inline-flex items-center gap-2 px-6 py-3 rounded-full bg-white/10 hover:bg-white/20 text-white font-semibold text-sm border border-white/20 transition-colors"
              >
                <Compass className="w-4 h-4" />
                <span>View App & Store Policies</span>
              </Link>
            </div>
          </div>
        </div>
      </section>
    </SubpageLayout>
  );
}
