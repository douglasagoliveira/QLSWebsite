import type { Category, Product, SiteSettings } from '../../types/catalog';

export function toAbsoluteUrl(pathOrUrl: string, siteUrl = 'https://qls.com.au'): string {
  const base = (siteUrl || 'https://qls.com.au').replace(/\/+$/, '');
  if (!pathOrUrl) return base;
  if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) return pathOrUrl;
  return `${base}${pathOrUrl.startsWith('/') ? '' : '/'}${pathOrUrl}`;
}

export function buildOrganizationAndWebsiteSchema(settings: SiteSettings) {
  const siteUrl = settings.seo_defaults.site_url || 'https://qls.com.au';
  const sameAs = [
    settings.company.social?.instagram,
    settings.company.social?.linkedin,
  ].filter(Boolean);

  return [
    {
      '@context': 'https://schema.org',
      '@type': 'Organization',
      '@id': `${siteUrl}/#organization`,
      name: settings.company.name,
      url: siteUrl,
      logo: toAbsoluteUrl('/QLS-Logo-Horizontal-White.png', siteUrl),
      email: settings.company.email,
      telephone: settings.company.phone,
      address: {
        '@type': 'PostalAddress',
        addressLocality: settings.company.locality,
        addressRegion: settings.company.region,
        addressCountry: settings.company.country,
      },
      ...(sameAs.length > 0 ? { sameAs } : {}),
    },
    {
      '@context': 'https://schema.org',
      '@type': 'WebSite',
      '@id': `${siteUrl}/#website`,
      url: siteUrl,
      name: settings.company.name,
      publisher: { '@id': `${siteUrl}/#organization` },
      potentialAction: {
        '@type': 'SearchAction',
        target: `${siteUrl}/products?q={search_term_string}`,
        'query-input': 'required name=search_term_string',
      },
    },
  ];
}

export function buildBreadcrumbSchema(
  items: { name: string; url: string }[],
  siteUrl = 'https://qls.com.au'
) {
  return {
    '@context': 'https://schema.org',
    '@type': 'BreadcrumbList',
    itemListElement: items.map((item, idx) => ({
      '@type': 'ListItem',
      position: idx + 1,
      name: item.name,
      item: toAbsoluteUrl(item.url, siteUrl),
    })),
  };
}

export function buildProductSchema(
  product: Product,
  category: Category | null,
  settings: SiteSettings
) {
  const siteUrl = settings.seo_defaults.site_url || 'https://qls.com.au';
  const prodUrl = toAbsoluteUrl(`/products/${product.slug}`, siteUrl);

  const additionalProperty: Record<string, any>[] = [];
  if (product.specs?.ip_rating) {
    additionalProperty.push({ '@type': 'PropertyValue', name: 'IP Rating', value: product.specs.ip_rating });
  }
  if (product.specs?.voltage) {
    additionalProperty.push({ '@type': 'PropertyValue', name: 'Voltage', value: product.specs.voltage });
  }
  if (product.specs?.cri) {
    additionalProperty.push({ '@type': 'PropertyValue', name: 'CRI', value: `≥${product.specs.cri}` });
  }
  if (product.specs?.cct_min && product.specs?.cct_max) {
    additionalProperty.push({
      '@type': 'PropertyValue',
      name: 'Colour Temperature',
      value: `${product.specs.cct_min}K–${product.specs.cct_max}K`,
    });
  }
  if (product.specs?.watts_per_m) {
    additionalProperty.push({
      '@type': 'PropertyValue',
      name: 'Power',
      value: `${product.specs.watts_per_m} W/m`,
    });
  }
  for (const [k, v] of Object.entries(product.specs?.extra || {})) {
    additionalProperty.push({
      '@type': 'PropertyValue',
      name: k.replace(/_/g, ' '),
      value: String(v),
    });
  }

  const availabilityMap: Record<string, string> = {
    in_stock: 'https://schema.org/InStock',
    out_of_stock: 'https://schema.org/OutOfStock',
    preorder: 'https://schema.org/PreOrder',
    made_to_order: 'https://schema.org/InStock',
    discontinued: 'https://schema.org/Discontinued',
  };

  const schema: Record<string, any> = {
    '@context': 'https://schema.org',
    '@type': 'Product',
    '@id': `${prodUrl}#product`,
    name: product.name,
    sku: product.sku,
    mpn: product.mpn || product.sku,
    description: product.seo_description || product.short_description || product.name,
    url: prodUrl,
    image: [
      toAbsoluteUrl(product.featured_image_url || '/img/living.jpg', siteUrl),
      ...(product.application_image_url ? [toAbsoluteUrl(product.application_image_url, siteUrl)] : []),
    ],
    brand: {
      '@type': 'Brand',
      name: product.brand || 'QLS',
    },
    manufacturer: {
      '@type': 'Organization',
      name: product.manufacturer || 'LEDYi Lighting',
    },
    ...(category ? { category: category.name } : {}),
    ...(product.gtin ? { gtin: product.gtin } : {}),
    ...(additionalProperty.length > 0 ? { additionalProperty } : {}),
  };

  // Only include Offer when a real price is displayed (when price_on_request is false or commerce_mode !== quote_only)
  if (!product.price_on_request && product.price != null) {
    const activePrice = product.sale_price ?? product.price;
    schema.offers = {
      '@type': 'Offer',
      url: prodUrl,
      priceCurrency: product.currency || 'AUD',
      price: activePrice.toFixed(2),
      availability: availabilityMap[product.availability] || 'https://schema.org/InStock',
      ...(product.sale_ends_at ? { priceValidUntil: product.sale_ends_at.slice(0, 10) } : {}),
    };
  }

  return schema;
}

export function buildCategoryCollectionSchema(
  category: Category,
  products: Product[],
  settings: SiteSettings
) {
  const siteUrl = settings.seo_defaults.site_url || 'https://qls.com.au';
  const catUrl = toAbsoluteUrl(`/categories/${category.slug}`, siteUrl);

  return {
    '@context': 'https://schema.org',
    '@type': 'CollectionPage',
    '@id': `${catUrl}#collection`,
    name: category.seo_title || `${category.name} | QLS`,
    description: category.seo_description || category.description || '',
    url: catUrl,
    mainEntity: {
      '@type': 'ItemList',
      numberOfItems: products.length,
      itemListElement: products.slice(0, 30).map((p, idx) => ({
        '@type': 'ListItem',
        position: idx + 1,
        url: toAbsoluteUrl(`/products/${p.slug}`, siteUrl),
        name: p.name,
      })),
    },
  };
}
