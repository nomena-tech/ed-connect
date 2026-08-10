'use strict';

const { z } = require('zod');

/**
 * Middleware de validation Zod. Utilise `schema` (Zod) sur `req.body`.
 * Renvoie 400 avec les détails d'erreurs en cas d'échec.
 */
function validateBody(schema) {
  return (req, res, next) => {
    const result = schema.safeParse(req.body);
    if (!result.success) {
      const errors = {};
      for (const issue of result.error.issues) {
        const key = issue.path.join('.') || '_';
        errors[key] = issue.message;
      }
      return res
        .status(400)
        .json({ message: 'Validation échouée.', errors });
    }
    req.body = result.data;
    next();
  };
}

/**
 * Valide un schéma Zod sur req.query.
 */
function validateQuery(schema) {
  return (req, res, next) => {
    const result = schema.safeParse(req.query);
    if (!result.success) {
      return res.status(400).json({
        message: 'Paramètres invalides.',
        errors: result.error.flatten(),
      });
    }
    req.validatedQuery = result.data;
    next();
  };
}

module.exports = { validateBody, validateQuery, z };