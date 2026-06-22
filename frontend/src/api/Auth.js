import api from './client';

export const authAPI = {
  register: (email, password, role) =>
    api.post('/auth/register', { email, password, role }),

  login: (email, password) =>
    api.post('/auth/login', { email, password }),

  me: () =>
    api.get('/auth/me'),

  getUsers: () =>
    api.get('/auth/users'),
};