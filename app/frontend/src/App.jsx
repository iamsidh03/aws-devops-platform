import { useEffect, useState } from 'react'
import { createTask, deleteTask, listTasks, setDone } from './api'

export default function App() {
  const [tasks, setTasks] = useState([])
  const [title, setTitle] = useState('')
  const [error, setError] = useState(null)
  const [loading, setLoading] = useState(true)

  async function refresh() {
    try {
      setTasks(await listTasks())
      setError(null)
    } catch (e) {
      setError(e.message)
    } finally {
      setLoading(false)
    }
  }

   useEffect(() => {
    let cancelled = false
    listTasks()
      .then((data) => {
        if (!cancelled) setTasks(data)
      })
      .catch((e) => {
        if (!cancelled) setError(e.message)
      })
      .finally(() => {
        if (!cancelled) setLoading(false)
      })
    return () => {
      cancelled = true
    }
  }, [])

  async function run(action) {
    try {
      await action()
      await refresh()
    } catch (e) {
      setError(e.message)
    }
  }

  function handleAdd(event) {
    event.preventDefault()
    const clean = title.trim()
    if (!clean) return
    run(async () => {
      await createTask(clean)
      setTitle('')
    })
  }

  return (
    <main className="container">
      <h1>Tasks</h1>

      <form onSubmit={handleAdd} className="add">
        <input
          value={title}
          onChange={(e) => setTitle(e.target.value)}
          placeholder="What needs doing?"
          maxLength={200}
          aria-label="New task"
        />
        <button type="submit">Add</button>
      </form>

      {error && <p className="error" role="alert">{error}</p>}

      {loading ? (
        <p>Loading…</p>
      ) : tasks.length === 0 ? (
        <p className="empty">No tasks yet.</p>
      ) : (
        <ul className="tasks">
          {tasks.map((task) => (
            <li key={task.id} className={task.done ? 'done' : ''}>
              <label>
                <input
                  type="checkbox"
                  checked={task.done}
                  onChange={() => run(() => setDone(task.id, !task.done))}
                />
                <span>{task.title}</span>
              </label>
              <button
                className="delete"
                onClick={() => run(() => deleteTask(task.id))}
                aria-label={`Delete ${task.title}`}
              >
                ✕
              </button>
            </li>
          ))}
        </ul>
      )}

      <footer>version {import.meta.env.VITE_APP_VERSION || 'dev'}</footer>
    </main>
  )
}
