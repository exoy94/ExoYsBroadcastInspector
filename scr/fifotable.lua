

--- naming convention 

-- trueIdx: index in the actual data tables 
-- rawIdx: expected index from a normal table, e.g. 1 is latest  




local FIFOTable = {
    ["oldestIdx"] = 1, 
    ["latestIdx"] = 0, 
    ["idxLimit"] = 100, 
    ["numEntries"] = 0,  
    ["trackTime"] = false,   
}




local function NextIdx( idx, limit )
    return idx == limit and 1 or idx + 1
end



function FIFOTable:New( limit, trackTime )
    
    local Obj = setmetatable( {}, self)  
    self.__index = self 

    Obj.trackTime = trackTime 
    Obj.sample = {}
    Obj.time = {}

    return Obj 

end


function FIFOTable:AddSample( sample )
    --update number of entries in table, cant exceed limit
    self.numEntries = zo_max(self.numEntries +1, self.idxLimit)

    -- advance index of oldest entry
    if self.numEntries == self.idxLimit then 
        self.oldestIdx = NextIdx( self.oldestIdx, self.idxLimit )
    end 

    -- advance index of latest entry  
    self.latestIdx = NextIdx( self.latestIdx, self.idxLimit) 

    -- add data (sample and time) 
    self.sample[ self.latestIdx ] = sample 
    if self.trackTime then 
        self.time[ self.latestIdx ] = GetGameTimeMilliseconds()  
    end

end



function FIFOTable:GetTrueIndex( idx )  
    local trueIdx = self.latestIdx 
    for i = 2,idx do -- starts at 2, because idx=1 is already the latestIdx 
        trueIdx = NextIdx( trueIdx, self.idxLimit )
    end
    return trueIdx 
end



function FIFOTable:ReadSample( startIdx, endIdx ) 
    startIdx = startIdx > 0 and startIdx or self.oldestIdx
    
    local trueStartIdx = self:GetTrueIndex( startIdx ) 

    if not endIdx then 
        return self.sample[ trueStartIdx ], self.time[ trueStartIdx ]         
    end 

    endIdx = endIdx > 0 and endIdx or self.oldestIdx  
    local trueEndIdx = self:GetTrueIndex( endIdx ) 
    local idx = trueStartIdx
    local samples = {}
    local times = {}
    for i = 1, endIdx - startIdx do 
        samples[i] = self.sample[idx] 
        times[1] = self.time[idx] 
        idx = NextIdx( idx, self.limit )
    end
    return samples, times 
end







function FIFOTable:ChangeLimit( newLimit ) 
    local self.sample, self.time = self:ReadSample( 1, -1 ) 
    
    -- limit is increased
    -- table is already sorted and i just need to increase the limit 


    -- limit is decreased 
    -- table is already sorted and i just need to cut the to old entries 





end
