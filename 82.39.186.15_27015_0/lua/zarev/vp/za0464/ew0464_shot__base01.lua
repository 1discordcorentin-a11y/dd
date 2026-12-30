-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_shot__base01.lua
local H = ...
local abs = H.abs
local band = H.band
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[1]
			r3 = (r1 + 0)
			r4 = A.ScaleAttr[4]
			r5 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r7 = (r1 + D[2][4])
			r1 = (r2 * 0)
			r8 = fma(r3, 0.050000000000000003, r1)
			r1 = floor(r8)
			r3 = (r8 * 6.28318548)
			r9 = cos(r3)
			r3 = (0.0 - r1)
			K[11] = (r8 + r3)
			r3 = (r7 * r7)
			r8 = (K[11] >= 0.5)
			K[9] = (r8 and 1.0 or 0.0)
			r8 = (r3 * 0)
			r3 = fma(r9, 0.5, 0.5)
			r9 = A.LocalVecAttr[1]
			r1 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r11 = fma(K[9], (-0.10000000149011612), 0.10000000149011612)
			r12 = (r8 * 0.5)
			r13 = (r12 * 0)
			r12 = (r8 * 0.5)
			r14 = (r12 * (-1))
			r12 = fma(r3, (-0.10000000149011612), 1.0)
			r3 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r16 = A.LocalPosAttr[3]
			r17 = fma(K[11], (-0.10000000149011612), 1.0)
			r18 = (r12 * 1)
			r12 = abs(r17)
			r17 = (r12 + (-0.0))
			r12 = mn(0.0, r2)
			r2 = (0.0 - r11)
			r11 = (r2 + 1.0)
			r2 = (r8 * 0.5)
			r8 = (r2 * 0)
			r2 = fma(0, r17, r18)
			r18 = abs(r11)
			r11 = (r18 + (-0.0))
			r18 = fma(r7, r9, r13)
			r13 = fma(r7, r1, r14)
			r14 = fma(0, r11, r2)
			r2 = fma(r18, r4, r3)
			r18 = (r12 + (-0.0))
			r12 = clamp(r18, 0.0, 1.0)
			r18 = fma(r7, r10, r8)
			r10 = fma(r13, r4, r15)
			r15 = (r14 * D[3][2])
			r13 = (r14 * D[3][3])
			r14 = (r2 * D[6][1])
			r8 = (r12 + r5)
			r12 = (r2 * D[4][1])
			r5 = fma(r18, r4, r16)
			r16 = (r2 * D[5][1])
			r2 = (r13 * 1)
			r13 = fma(r10, D[6][2], r14)
			r14 = (r15 * 1)
			r15 = fma(r10, D[4][2], r12)
			r12 = fma(r10, D[5][2], r16)
			K[13] = (r2 * r6)
			r2 = fma(r5, D[6][3], r13)
			r13 = fma(r5, D[4][3], r15)
			K[7] = (r14 * r8)
			r8 = fma(r5, D[5][3], r12)
			K[8] = (r13 + D[4][4])
			K[10] = (r8 + D[5][4])
			r8 = (K[8] * W[11][1])
			r13 = (K[8] * W[10][1])
			K[14] = (r2 + D[6][4])
			r2 = fma(K[10], W[11][2], r8)
			r8 = fma(K[10], W[10][2], r13)
			r13 = fma(K[14], W[11][3], r2)
			r2 = fma(K[14], W[10][3], r8)
			r8 = (r13 + W[11][4])
			r13 = (r2 + W[10][4])
			r2 = fma(0.0, r13, r8)
			r5 = fma(0.0, r8, r13)
			r8 = (1.0 / r2)
			r2 = (r5 * 0)
			r13 = (0.0 - r8)
			r12 = fma(r2, r13, 0)
			r13 = (0.0 - r12)
			r12 = (r5 + r13)
			r13 = (r8 * r12)
			r8 = (0.0 - W[18][2])
			r12 = fma(r13, W[18][4], r8)
			r8 = (1.0 / r12)
			r12 = (0.0 - W[18][3])
			r13 = fma(r8, r12, (-0.099999986588954926))
			r8 = (r13 * 0.71428570744334441)
			r13 = clamp(r8, 0.0, 1.0)
			K[12] = (r13 <= 0.0)
			if (not K[12]) then
			else
				K[15] = (W[18][2] * 5.0)
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			r6 = K[11]
			r8 = K[9]
			if r7 then
				r8 = 0.5
			end
			r9 = r8
			if r5 then
				r6 = 0.5
			end
			r8 = r6
			if (not r7) then
				r9 = (-0.5)
			end
			if (not r5) then
				r8 = (-0.5)
			end
			r5 = fma(0.5, 0, r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[7] * r5)
			r5 = (K[13] * r9)
			r9 = (r8 * W[12][1])
			r7 = fma(r5, W[12][2], r9)
			r9 = (r8 * W[13][1])
			r6 = (r8 * W[14][1])
			r8 = fma(0.0, W[12][3], r7)
			r7 = fma(r5, W[13][2], r9)
			r9 = fma(r5, W[14][2], r6)
			r6 = fma(0.0, W[13][3], r7)
			r7 = (r8 + W[12][4])
			r8 = fma(0.0, W[14][3], r9)
			r9 = (r6 + W[13][4])
			r6 = (r7 + K[8])
			r7 = (r9 + K[10])
			r9 = (r8 + W[14][4])
			r8 = (r6 * W[0][1])
			r5 = (r6 * W[1][1])
			r10 = (r6 * W[11][1])
			r11 = (r6 * W[9][1])
			r12 = (r9 + K[14])
			r9 = fma(r7, W[0][2], r8)
			r8 = (r6 * W[2][1])
			r13 = fma(r7, W[1][2], r5)
			r5 = (r6 * W[8][1])
			r14 = fma(r12, W[0][3], r9)
			r9 = (r6 * W[3][1])
			r6 = fma(r7, W[2][2], r8)
			r8 = fma(r12, W[1][3], r13)
			r13 = (r14 + W[0][4])
			r14 = fma(r7, W[3][2], r9)
			r9 = fma(r7, W[11][2], r10)
			r10 = fma(r12, W[2][3], r6)
			r6 = (r8 + W[1][4])
			r8 = (r13 * W[7][1])
			r15 = (r13 * W[6][1])
			r13 = (r10 + W[2][4])
			r10 = fma(r6, W[7][2], r8)
			r8 = fma(r6, W[6][2], r15)
			r15 = fma(r7, W[9][2], r11)
			r11 = (r13 + 0)
			r13 = fma(r7, W[8][2], r5)
			r5 = fma(r11, W[7][3], r10)
			r10 = fma(r11, W[6][3], r8)
			r8 = fma(r12, W[3][3], r14)
			r14 = (r8 + W[3][4])
			r8 = fma(r14, W[7][4], r5)
			r5 = (1.0 / r8)
			r8 = fma(r14, W[6][4], r10)
			r10 = fma(r12, W[11][3], r9)
			r9 = fma(r12, W[9][3], r15)
			r15 = fma(r12, W[8][3], r13)
			r13 = (r8 * r5)
			r5 = (r10 + W[11][4])
			r10 = (r9 + W[9][4])
			r9 = (r15 + W[8][4])
			r15 = (r13 * r5)
			r2 = r9
			r4 = r10
			r1 = r15
			r3 = r5
			if (not K[12]) then
			else
				r1 = K[15]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

