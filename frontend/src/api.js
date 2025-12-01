const API_BASE = import.meta.env.VITE_API_BASE ? import.meta.env.VITE_API_BASE : (window._API_BASE || '')

let AUTH = null

export function setAuthToken(token) {
  if (token) {
    AUTH = 'Bearer ' + token
  } else {
    AUTH = null
  }
}

export async function login(username, password){
  const res = await fetch(`${API_BASE}/api/auth/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ username, password })
  })
  return res
}

function authHeaders() {
  return AUTH ? { 'Authorization': AUTH } : {}
}

export async function getResources(){
  const res = await fetch(`${API_BASE}/api/resources`, { headers: { ...authHeaders() } })
  return res.json()
}

export async function createBooking(payload){
  return fetch(`${API_BASE}/api/bookings`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', ...authHeaders() },
    body: JSON.stringify(payload)
  })
}

export async function createResource(resource){
  return fetch(`${API_BASE}/api/resources`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', ...authHeaders() },
    body: JSON.stringify(resource)
  })
}

export async function updateResource(id, resource){
  return fetch(`${API_BASE}/api/resources/${id}`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json', ...authHeaders() },
    body: JSON.stringify(resource)
  })
}

export async function deleteResource(id){
  return fetch(`${API_BASE}/api/resources/${id}`, {
    method: 'DELETE',
    headers: { ...authHeaders() }
  })
}