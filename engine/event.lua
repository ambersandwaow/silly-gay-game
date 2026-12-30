Event = Object:extend()

Queues = {graphic = {}, physics = {}, engine = {}}
Event.count = 0


function Event:init(func, t)
    assert(type(func) == "function", 'event function is not a function')
    t = t or {}
    t.queue = t.queue or 'physics'
    self.func = func
    self.delay = t.delay or 0.1
    self.origDelay = self.delay
    for i, v in pairs(t) do
        self[i] = v
    end
    Queues[t.queue][#Queues[t.queue]+1] = self
    Event.count = Event.count + 1
end

function Event:update(dt)
    for _, queue in pairs(Queues) do
        if not queue.pause then
            for _, event in ipairs(queue) do
                event.delay = event.delay - dt
                if event.delay <= 0 then
                    if not event.completed and event.func(dt, event) then
                        event.completed = true
                    end
                    if event.completed then
                        if event.nokill then
                            event.completed = false
                        else
                            table.removee(queue, event)
                            Event.count = Event.count - 1
                        end
                    end
                    if event.loop then
                        event.delay = event.origDelay
                    end
                end
            end
        end
    end
end

function Event.clear(queue)
    for name, q in pairs(Queues) do
        q.pause = nil
        if not queue or name == queue then
            for _, event in pairs(q) do
                if not event.nokill then
                    table.removee(q, event)
                    Event.count = Event.count - 1
                end
            end
        end
    end
end