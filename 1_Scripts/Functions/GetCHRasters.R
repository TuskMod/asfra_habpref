
getCHrasters <- function(ch_list, lcd_dir, tc_dir, mast_dir, rd1_dir, rd2_dir, rd3_dir, drt, rgd_dir, prcp, tmax, tmin){

# re-read rasters in original resolution for model training
    lcd_30m <- rast(lcd_dir)
    tc <- readRaster(tc_dir, resl=NULL)
    mast <- readRaster(mast_dir, resl=NULL)
    rd1 <- readRaster(rd1_dir, resl=NULL)
    rd2 <- readRaster(rd2_dir, resl=NULL)
    rd3 <- readRaster(rd3_dir, resl=NULL)
#     drt <- readRaster(drt_dir, resl=NULL)
    rgd <- readRaster(rgd_dir, resl=NULL)
#     prcp <- readRaster(prcp_dir, resl=NULL)
#     tmax <- readRaster(tmax_dir, resl=NULL)
#     tmin <- readRaster(tmin_dir, resl=NULL)

    ch_listv <- svc(lapply(ch_list, vect))

    ids <- names(ch_list)
    ch_rasts <- vector(mode="list",length=length(ids))
    names(ch_rasts) <- ids
    names(tc) <- 'tc'
    names(mast) <- 'mast'
    names(rd1) <- 'rd1'
    names(rd2) <- 'rd2'
    names(rd3) <- 'rd3'
    names(drt) <- 'drt'
    names(rgd) <- 'rgd'
    names(prcp) <- 'prcp'
    names(tmax) <- 'tmax'
    names(tmin) <- 'tmin'

    for(i in 1:length(ids)){
        print(paste0("making raster for id ", i, " of ", length(ids)))
        ch <- ch_listv[[i]]
        chWGS <- terra::project(ch, y=lcd_30m)
        #crop by home range polygon
        lci <- terra::crop(lcd_30m, chWGS)
        tci <- terra::crop(tc, ch)
        masti <- terra::crop(mast, ch)
        rd1i <- terra::crop(rd1, ch)
        rd2i <- terra::crop(rd2, ch)
        rd3i <- terra::crop(rd3, ch)
        drti <- terra::crop(drt, ch)
        rgdi <- terra::crop(rgd, ch)
        prcpi <- terra::crop(prcp, ch)
        tmaxi <- terra::crop(tmax, ch)
        tmini <- terra::crop(tmin, ch)
        # recode land classes to match what will be used in the simulations
        lci <- RecodeLandClass(lci)
        # keep as 30m raster for more detailed analysis of gps movement data
        lci <- project(lci, y=tci, method='near')
        #make dummy coded version
        lc_dummy <- segregate(lci)
        lcbl <- c(impose(sprc(lc_dummy, tci, masti, rd1i, rd2i, rd3i, drti, rgdi, prcpi, tmaxi, tmini), tci))
        ch_rasts[[i]] <- lcbl
    }
    ch_rasts_sprc <- terra::sprc(ch_rasts)
    return(ch_rasts_sprc)
}
