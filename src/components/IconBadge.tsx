import {
  ArrowLeftRight,
  Banknote,
  Briefcase,
  Car,
  Coffee,
  Coins,
  CreditCard,
  Gamepad2,
  Gift,
  GraduationCap,
  HeartPulse,
  Home,
  Landmark,
  MoreHorizontal,
  Package,
  Plane,
  Repeat,
  ShoppingBag,
  Smartphone,
  Store,
  TrendingUp,
  Utensils,
  Wallet,
  Wifi,
  Zap,
} from 'lucide-react';
import type { IconKey } from '../types/finance';

export function CategoryIcon({
  name,
  className = 'w-5 h-5',
  strokeWidth = 1.9,
}: {
  name: IconKey | 'transfer';
  className?: string;
  strokeWidth?: number;
}) {
  const props = { className, strokeWidth };
  switch (name) {
    case 'utensils':
      return <Utensils {...props} />;
    case 'car':
      return <Car {...props} />;
    case 'shopping-bag':
      return <ShoppingBag {...props} />;
    case 'home':
      return <Home {...props} />;
    case 'zap':
      return <Zap {...props} />;
    case 'heart-pulse':
      return <HeartPulse {...props} />;
    case 'gamepad-2':
      return <Gamepad2 {...props} />;
    case 'coffee':
      return <Coffee {...props} />;
    case 'graduation-cap':
      return <GraduationCap {...props} />;
    case 'plane':
      return <Plane {...props} />;
    case 'smartphone':
      return <Smartphone {...props} />;
    case 'repeat':
      return <Repeat {...props} />;
    case 'briefcase':
      return <Briefcase {...props} />;
    case 'trending-up':
      return <TrendingUp {...props} />;
    case 'gift':
      return <Gift {...props} />;
    case 'wallet':
      return <Wallet {...props} />;
    case 'landmark':
      return <Landmark {...props} />;
    case 'credit-card':
      return <CreditCard {...props} />;
    case 'banknote':
      return <Banknote {...props} />;
    case 'coins':
      return <Coins {...props} />;
    case 'wifi':
      return <Wifi {...props} />;
    case 'store':
      return <Store {...props} />;
    case 'package':
      return <Package {...props} />;
    case 'more-horizontal':
      return <MoreHorizontal {...props} />;
    case 'transfer':
    default:
      return <ArrowLeftRight {...props} />;
  }
}
