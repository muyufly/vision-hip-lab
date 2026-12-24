"""Run from this directory. A new solution per trial isolates tracking state."""
from pathlib import Path
import argparse, json, time, statistics, platform
import cv2, torch, ultralytics
from ultralytics import solutions

def rect(x,y,w,h):
    return [(x,y),(x+w,y),(x+w,y+h),(x,y+h)]

wide=rect(20,50,600,290)
small=rect(190,105,260,200)
tests={
 'ObjectCounter':(dict(region=[(0,180),(639,180)]),dict(region=[(320,0),(320,359)])),
 'QueueManager':(dict(region=wide),dict(region=small)),
 'RegionCounter':(dict(region={'West':rect(1,1,315,355),'East':rect(324,1,313,355)}),dict(region={'Near':rect(1,181,636,176),'Far':rect(1,1,636,178)})),
 'TrackZone':(dict(region=wide),dict(region=small)),
 'Heatmap':(dict(colormap=cv2.COLORMAP_JET),dict(colormap=cv2.COLORMAP_HOT)),
 'ObjectBlurrer':(dict(blur_ratio=.12),dict(blur_ratio=.55)),
 'VisionEye':(dict(vision_point=(320,355)),dict(vision_point=(5,5))),
 'SpeedEstimator':(dict(fps=30,meter_per_pixel=.02,max_hist=8),dict(meter_per_pixel=.05))
}

def run(name,case):
    base,change=tests[name]
    config=dict(classes=[0],model='yolo26n.pt',device='0',tracker='bytetrack.yaml',
                verbose=False,conf=.25,line_width=1,**base)
    config.update(dict(A={},B=change,C=dict(conf=.55),D=dict(model='yolo26s.pt'))[case])
    task=getattr(solutions,name)(**config)
    folder=out/(name+'_'+case)
    folder.mkdir(exist_ok=True)
    rows=[]
    for i,im in enumerate(frames,1):
        torch.cuda.synchronize()
        start=time.perf_counter()
        res=task(im.copy())
        torch.cuda.synchronize()
        ms=(time.perf_counter()-start)*1000
        rows.append(dict(frame=i,ms=round(ms,3),tracks=res.total_tracks,
            enter=res.in_count,leave=res.out_count,queue=res.queue_count,
            regions=dict(res.region_counts or {}),speeds=dict(res.speed_dict or {})))
        if i in (1,31,62):
            cv2.imwrite(str(folder/f'{i}.jpg'),res.plot_im,[cv2.IMWRITE_JPEG_QUALITY,96])
    summary=dict(mean=round(statistics.mean(r['tracks'] for r in rows),2),
                 median_ms=round(statistics.median(r['ms'] for r in rows[5:]),2))
    (folder/'results.json').write_text(json.dumps(dict(config=config,summary=summary,frames=rows),indent=2,default=float))
    print(name,case,summary,flush=True)

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('tasks',nargs='*')
    parser.add_argument('--out',default='results')
    args=parser.parse_args()
    out=Path(args.out)
    out.mkdir(exist_ok=True)
    env=dict(os=platform.platform(),python=platform.python_version(),torch=torch.__version__,
             hardware=torch.cuda.get_device_name(0),ultralytics=ultralytics.__version__,opencv=cv2.__version__)
    print(env,flush=True)
    (out/'env.json').write_text(json.dumps(env,indent=2))
    cap=cv2.VideoCapture('input.mp4')
    frames=[]
    while True:
        ok,frame=cap.read()
        if not ok: break
        frames.append(frame)
    cap.release()
    assert len(frames)==62 and frames[0].shape[:2]==(360,640)
    for name in args.tasks or tests:
        for case in 'ABCD': run(name,case)

