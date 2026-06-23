import java.util.LinkedList;
import java.util.Queue;
import java.util.concurrent.locks.Condition;
import java.util.concurrent.locks.ReentrantLock;

public class MatchMakerImpl implements MatchMaker {
    private final ReentrantLock lock = new ReentrantLock();
    private final Condition[] cond = new Condition[];
        
    private Queue<BoundedBuffer> waitingC = new LinkedList<>();
    private Queue<BoundedBuffer> waitingP = new LinkedList<>();

    private int waitC = 0;
    private int waitP = 0;
    
    public MatchMakerImpl {
        cond[0] = lock.newCondition();
        cond[1] = lock.newCondition();
    }

    public BoundedBuffer waitForConsumer(){
        lock.lock();
        try {
            while(waitC == 0) {
                waitP++;
                cond[1].await();
                waitP--;
            }
            waitC--;
            BoundedBuffer buffer = new BoundedBuffer();
            waitingC.add(buffer);
            cond[0].signal();
            return buffer;
        } finally {
            lock.unlock();
        }
    }

    public BoundedBuffer waitForProducer(){
        lock.lock();
        try {
            while(waitP == 0) {
                waitC++;
                cond[0].await();
                waitC--;
            }
            waitP--;
            BoundedBuffer buffer = new BoundedBuffer();
            waitingP.add(buffer);
            cond[1].signal();
            return buffer;
        } finally {
            lock.unlock();
        }
    }
}