import React, {useEffect, useState} from 'react'
import { getResources, createBooking, login, setAuthToken, createResource, updateResource, deleteResource } from './api'

export default function App(){
  const [resources, setResources] = useState([])
  const [form, setForm] = useState({resourceId: '', customerName: '', startTime: '', endTime: ''})
  const [message, setMessage] = useState('')

  useEffect(()=>{ fetchResources() }, [])

  async function fetchResources(){
    const r = await getResources()
    setResources(r)
    if(r.length) setForm(f=>({ ...f, resourceId: r[0].id }))
  }

  async function submit(e){
    e.preventDefault()
    setMessage('')
    const payload = {
      resourceId: Number(form.resourceId),
      customerName: form.customerName,
      startTime: form.startTime,
      endTime: form.endTime
    }
    const res = await createBooking(payload)
    if (res.ok) {
      setMessage('Booking created')
      setForm({resourceId: form.resourceId, customerName: '', startTime: '', endTime: ''})
    } else {
      const txt = await res.text()
      setMessage(`Error: ${res.status} ${txt}`)
    }
  }

  // Admin helpers
  const [admin, setAdmin] = useState({username:'', password:''})
  const [isAdminLogged, setIsAdminLogged] = useState(false)
  const [newResource, setNewResource] = useState({name:'', description:'', capacity:1})
  const [editingId, setEditingId] = useState(null)
  const [editForm, setEditForm] = useState({name:'', description:'', capacity:1})

  async function loginAdmin(e){
    e.preventDefault()
    setMessage('')
    const res = await login(admin.username, admin.password)
    if (res.ok) {
      const body = await res.json()
      setAuthToken(body.token)
      setIsAdminLogged(true)
      setMessage('Logged in')
      fetchResources()
    } else {
      const txt = await res.text()
      setMessage('Login failed: ' + txt)
    }
  }

  function logoutAdmin(){
    setAuthToken(null)
    setIsAdminLogged(false)
  }

  async function createNewResource(e){
    e.preventDefault()
    const res = await createResource(newResource)
    if (res.ok) {
      setNewResource({name:'', description:'', capacity:1})
      fetchResources()
    } else {
      const txt = await res.text()
      setMessage(`Error creating resource: ${res.status} ${txt}`)
    }
  }

  async function removeResource(id){
    if (!confirm('Delete resource #' + id + '?')) return
    const res = await deleteResource(id)
    if (res.ok) fetchResources()
    else setMessage('Error deleting resource: ' + res.status)
  }

  function startEdit(r){
    setEditingId(r.id)
    setEditForm({ name: r.name, description: r.description, capacity: r.capacity })
  }

  async function saveEdit(e){
    e.preventDefault()
    const res = await updateResource(editingId, editForm)
    if (res.ok) {
      setEditingId(null)
      fetchResources()
    } else {
      const txt = await res.text()
      setMessage(`Error updating resource: ${res.status} ${txt}`)
    }
  }

  function cancelEdit(){
    setEditingId(null)
  }

  return (
    <div className="container">
      <h1>Booking System (React)</h1>
      <section>
        <h2>Resources</h2>
        <ul>
          {resources.map(r=> <li key={r.id}>{r.name} — {r.description} (cap {r.capacity})</li>)}
        </ul>
      </section>

      <section>
        <h2>Create Booking</h2>
        <form onSubmit={submit}>
          <label>Resource
            <select value={form.resourceId} onChange={e=>setForm({...form, resourceId: e.target.value})}>
              {resources.map(r=> <option key={r.id} value={r.id}>{r.name}</option>)}
            </select>
          </label>
          <label>Your name <input value={form.customerName} onChange={e=>setForm({...form, customerName: e.target.value})} required /></label>
          <label>Start <input type="datetime-local" value={form.startTime} onChange={e=>setForm({...form, startTime: e.target.value})} required /></label>
          <label>End <input type="datetime-local" value={form.endTime} onChange={e=>setForm({...form, endTime: e.target.value})} required /></label>
          <button type="submit">Book</button>
        </form>
        <div className="message">{message}</div>
      </section>

      <section>
        <h2>Admin</h2>
        {!isAdminLogged ? (
          <form onSubmit={loginAdmin}>
            <label>Username <input value={admin.username} onChange={e=>setAdmin({...admin, username:e.target.value})} required /></label>
            <label>Password <input type="password" value={admin.password} onChange={e=>setAdmin({...admin, password:e.target.value})} required /></label>
            <button type="submit">Login as Admin</button>
          </form>
        ) : (
          <div>
            <h3>Manage resources</h3>
            <form onSubmit={createNewResource}>
              <label>Name <input value={newResource.name} onChange={e=>setNewResource({...newResource, name:e.target.value})} required /></label>
              <label>Description <input value={newResource.description} onChange={e=>setNewResource({...newResource, description:e.target.value})} /></label>
              <label>Capacity <input type="number" value={newResource.capacity} onChange={e=>setNewResource({...newResource, capacity:Number(e.target.value)})} /></label>
              <button type="submit">Create Resource</button>
            </form>

            <ul>
              {resources.map(r=> (
                <li key={r.id}>
                  {editingId === r.id ? (
                    <form onSubmit={saveEdit} style={{display:'inline-block', marginLeft:8}}>
                      <input value={editForm.name} onChange={e=>setEditForm({...editForm, name:e.target.value})} required />
                      <input value={editForm.description} onChange={e=>setEditForm({...editForm, description:e.target.value})} />
                      <input type="number" value={editForm.capacity} onChange={e=>setEditForm({...editForm, capacity:Number(e.target.value)})} style={{width:80}} />
                      <button type="submit">Save</button>
                      <button type="button" onClick={cancelEdit}>Cancel</button>
                    </form>
                  ) : (
                    <>
                      {r.name} — {r.description} (cap {r.capacity})
                      <button onClick={()=>startEdit(r)} style={{marginLeft:8}}>Edit</button>
                      <button onClick={()=>removeResource(r.id)} style={{marginLeft:6}}>Delete</button>
                    </>
                  )}
                </li>
              ))}
            </ul>
            <div style={{marginTop:8}}>
              <button onClick={logoutAdmin}>Logout</button>
            </div>
          </div>
        )}
      </section>
    </div>
  )
}