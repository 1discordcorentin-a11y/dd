-- oink.industries
-- lua source: lua/zarev/vp/za0405/ew0405_bullet__grain.lua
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
local sin = H.sin
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25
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
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = (r1 + 13)
			r5 = (r4 * 1)
			r6 = fma(r2, 0.03125, r5)
			r5 = mn(0.0, r4)
			r2 = (r6 * 6.28318548)
			r7 = floor(r6)
			r8 = (r5 + (-0.0))
			r5 = clamp(r8, 0.0, 1.0)
			r8 = cos(r2)
			r2 = A.ScaleAttr[1]
			r9 = (0.0 - r7)
			r7 = (r6 + r9)
			r6 = fma(r8, 0.5, 0.5)
			r8 = (r7 >= 0.5)
			r9 = (r8 and 1.0 or 0.0)
			r8 = fma(r7, (-0.30000001192092896), 1.0)
			K[18] = fma(r6, (-0.30000001192092896), 1.0)
			r6 = fma(r9, (-0.30000001192092896), 0.30000001192092896)
			r9 = abs(r8)
			r8 = (r9 + (-0.0))
			r9 = (K[18] * 1)
			r7 = (0.0 - r6)
			r6 = (r7 + 1.0)
			r7 = fma(0, r8, r9)
			r9 = (r5 + r2)
			r2 = abs(r6)
			r6 = (r2 + (-0.0))
			r2 = fma(0, r6, r7)
			r6 = (1.0 / r3)
			r3 = (r1 * r6)
			r6 = (r3 >= 0)
			r7 = (r6 and 1.0 or 0.0)
			r6 = A.RandomAttr[2]
			r5 = fma(r7, (-1), 1)
			r8 = fma(r7, (-1), 1)
			r10 = A.EmtMat1Attr[1]
			r11 = A.EmtMat1Attr[2]
			r12 = A.EmtMat1Attr[3]
			r13 = A.EmtMat1Attr[4]
			r14 = A.EmtMat2Attr[1]
			r15 = A.EmtMat2Attr[2]
			r16 = A.EmtMat2Attr[3]
			r17 = A.EmtMat2Attr[4]
			r18 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r20 = A.LocalPosAttr[3]
			r21 = A.EmtMat0Attr[1]
			r22 = A.EmtMat0Attr[2]
			r23 = A.EmtMat0Attr[3]
			r24 = A.EmtMat0Attr[4]
			r25 = (r18 * r14)
			r14 = (r18 * r10)
			r10 = fma(r19, r15, r25)
			r25 = fma(r20, r16, r10)
			r16 = (r18 * r21)
			r21 = A.RandomAttr[3]
			r18 = fma(r19, r22, r16)
			r22 = fma(r19, r11, r14)
			r14 = fma(r20, r12, r22)
			r12 = fma(r20, r23, r18)
			r20 = (r4 * 2.0)
			r23 = floor(r20)
			r20 = (r21 * 2.0)
			r18 = floor(r20)
			K[8] = (r14 + r13)
			r13 = (r3 + (-0.76999998092651367))
			K[13] = (r12 + r24)
			r12 = (r4 + r6)
			r24 = (r6 + r21)
			r14 = (r6 * 2.0)
			r20 = fma(r12, 0.5, (-0.5))
			r12 = floor(r14)
			r14 = (r23 < 0.0)
			r22 = (r14 and 1.0 or 0.0)
			r14 = fma(r24, 0.5, (-0.5))
			r24 = (r23 > 0.0)
			r23 = (r24 and 1.0 or 0.0)
			r24 = (r18 < 0.0)
			r11 = (r24 and 1.0 or 0.0)
			r24 = (0.0 - r22)
			r22 = (r24 + r23)
			r23 = (r3 + 0)
			r24 = fma((-2.6956519710995246), r13, 1)
			r19 = (r12 < 0.0)
			r16 = (r19 and 1.0 or 0.0)
			r19 = (r22 * 0)
			r22 = fma(0, r23, 1)
			r10 = fma(0, r23, 1)
			K[11] = (r25 + r17)
			r17 = fma((-2.6956519710995246), r13, 1)
			r13 = (r12 > 0.0)
			r12 = (r13 and 1.0 or 0.0)
			r13 = (r18 > 0.0)
			r18 = (r13 and 1.0 or 0.0)
			r13 = (r3 >= 0.76999998092651367)
			r25 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r16)
			r16 = (r13 + r12)
			r12 = (r4 + r21)
			r13 = (0.0 - r11)
			r11 = (r13 + r18)
			r13 = (r20 * 0)
			r20 = (0.0 - r7)
			r18 = fma(r25, r20, r7)
			r20 = fma(r12, 0.5, (-0.5))
			r12 = (r14 * 0)
			r14 = A.InitRotateAttr[1]
			r7 = A.InitRotateAttr[2]
			r23 = A.InitRotateAttr[3]
			r15 = (r11 * 0)
			r11 = fma(r22, r18, r8)
			r8 = (r20 * 0)
			r20 = fma(r10, r18, r5)
			r5 = (r16 * 0)
			r16 = (r3 >= 1)
			r3 = (r16 and 1.0 or 0.0)
			r16 = fma(r13, 2.0, 0)
			r13 = fma(r8, 2.0, 0)
			r8 = fma(r12, 2.0, 0)
			r12 = (0.0 - r3)
			r18 = fma(r25, r12, r25)
			r12 = (r13 * r19)
			r25 = (r19 * r23)
			r19 = fma(r24, r18, r11)
			r24 = fma(r17, r18, r20)
			r18 = fma(r12, (-2.0), r13)
			r12 = fma(r25, (-2.0), r23)
			r25 = fma(r3, 0.37999999523162842, r19)
			r19 = fma(r3, 0.37999999523162842, r24)
			r3 = (r16 * r5)
			r24 = fma(r3, (-2.0), r16)
			r16 = (r8 * r15)
			r3 = fma(r16, (-2.0), r8)
			r8 = (r5 * r14)
			r5 = (r21 + (-0.5))
			r21 = (r15 * r7)
			r15 = fma(r8, (-2.0), r14)
			r8 = (r2 * D[3][2])
			r14 = fma(r5, 6.2831854820251465, r12)
			r5 = (r2 * D[3][3])
			r2 = fma(r21, (-2.0), r7)
			r21 = (r25 * r8)
			r25 = (r19 * r5)
			r5 = fma(r18, r1, r14)
			r14 = A.ScaleAttr[2]
			r18 = (r4 + (-0.5))
			r4 = (r6 + (-0.5))
			r6 = fma(r18, 0, r15)
			r18 = fma(r4, 0, r2)
			r2 = fma(r24, r1, r6)
			K[7] = (r9 * r21)
			r9 = fma(r3, r1, r18)
			K[16] = (r25 * r14)
			r14 = sin(r2)
			r25 = cos(r2)
			r2 = cos(r9)
			r18 = sin(r9)
			r9 = cos(r5)
			r3 = sin(r5)
			r5 = (r14 * r2)
			r1 = (r25 * r18)
			K[17] = (r9 * r14)
			r21 = (r14 * r18)
			K[14] = (r9 * r25)
			r14 = (r25 * r2)
			K[15] = (r9 * r2)
			r9 = (0.0 - r1)
			K[12] = fma(r3, r5, r9)
			K[10] = (0.0 - r3)
			K[9] = fma(r3, r14, r21)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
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
			r4 = 0
			r3 = 1
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			r7 = K[18]
			if r5 then
				r7 = 0.5
			end
			r6 = r7
			if (not r5) then
				r6 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r6)
			r6 = (K[7] * r5)
			r5 = (K[16] * r8)
			r8 = (r5 * K[10])
			r7 = (r5 * K[14])
			r9 = fma(r6, K[15], r8)
			r8 = (r5 * K[17])
			r5 = (0.0 + r9)
			r9 = fma(r6, K[9], r7)
			r7 = fma(r6, K[12], r8)
			r8 = (r5 * W[12][1])
			r6 = (r5 * W[14][1])
			r10 = (r5 * W[13][1])
			r5 = (0.0 + r9)
			r9 = (0.0 + r7)
			r7 = fma(r5, W[12][2], r8)
			r8 = fma(r5, W[14][2], r6)
			r6 = fma(r5, W[13][2], r10)
			r5 = fma(r9, W[12][3], r7)
			r7 = fma(r9, W[14][3], r8)
			r8 = fma(r9, W[13][3], r6)
			r9 = (r5 + W[12][4])
			r5 = (K[13] + r9)
			r9 = (r8 + W[13][4])
			r8 = (r7 + W[14][4])
			r7 = (K[8] + r9)
			r9 = (K[11] + r8)
			r8 = (r5 * W[9][1])
			r6 = (r5 * W[11][1])
			r10 = (r5 * W[10][1])
			r11 = (r5 * W[8][1])
			r5 = fma(r7, W[9][2], r8)
			r8 = fma(r7, W[11][2], r6)
			r6 = fma(r7, W[10][2], r10)
			r10 = fma(r7, W[8][2], r11)
			r11 = fma(r9, W[11][3], r8)
			r8 = fma(r9, W[10][3], r6)
			r6 = fma(r9, W[9][3], r5)
			r5 = fma(r9, W[8][3], r10)
			r9 = (r11 + W[11][4])
			r11 = (r8 + W[10][4])
			r8 = (r6 + W[9][4])
			r6 = (r5 + W[8][4])
			r2 = r6
			r4 = r8
			r1 = r11
			r3 = r9
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

