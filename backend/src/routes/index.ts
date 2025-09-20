import { Router } from 'express';
import authRoutes from './auth';
import healthRoutes from './health';
import productRoutes from './products';
import investmentRoutes from './investments';
import loggingRoutes from './logging';

const router = Router();

router.use('/auth', authRoutes);
router.use('/health', healthRoutes);
router.use('/products', productRoutes);
router.use('/investments', investmentRoutes);
router.use('/logging', loggingRoutes);

export default router;
