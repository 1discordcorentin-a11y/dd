-- oink.industries
-- lua source: lua/zarev/vp/za0473/ew0473_charge__stone.lua
local H = ...
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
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
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r4 = (r5 + (-0.0))
			r5 = clamp(r4, 0.0, 1.0)
			r4 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r2 = A.LocalPosAttr[3]
			r6 = A.EmtMat1Attr[1]
			r7 = A.EmtMat1Attr[2]
			r8 = A.EmtMat1Attr[3]
			r9 = A.EmtMat1Attr[4]
			r10 = A.EmtMat2Attr[1]
			r11 = A.EmtMat2Attr[2]
			r12 = A.EmtMat2Attr[3]
			r13 = A.EmtMat2Attr[4]
			r14 = A.EmtMat0Attr[1]
			r15 = A.EmtMat0Attr[2]
			r16 = A.EmtMat0Attr[3]
			r17 = A.EmtMat0Attr[4]
			r18 = (r3 + 0)
			r19 = (r3 >= 0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = (r3 + (-0.25))
			r21 = (r3 + (-0.75))
			r22 = (r3 + (-0.88999998569488525))
			r23 = fma(r20, 0, 0)
			r24 = (r5 * r6)
			r6 = (r5 * r10)
			r10 = fma(r1, r7, r24)
			r24 = (r5 * r14)
			r14 = fma(r1, r11, r6)
			r6 = fma(r2, r8, r10)
			r10 = fma(r1, r15, r24)
			r24 = fma(r2, r12, r14)
			r14 = fma(r2, r16, r10)
			r2 = fma((-1.2142859575700036), r21, 1)
			r10 = fma(4, r18, 0)
			r16 = (r3 >= 0.25)
			r12 = (r16 and 1.0 or 0.0)
			r16 = fma(4, r18, 0)
			r15 = fma(4, r18, 0)
			r18 = fma(r20, 0, 0)
			r1 = fma(r20, 0, 0)
			r8 = fma(0, r19, 1)
			r11 = (0.0 - r12)
			r5 = fma(r20, r11, r20)
			r11 = fma(0, r19, 1)
			r20 = (r3 >= 0.75)
			r7 = (r20 and 1.0 or 0.0)
			r20 = fma(0, r19, 1)
			r19 = fma((-1.2142859575700036), r21, 1)
			r25 = fma((-3.4285719151400067), r22, 0.82999998331069946)
			r26 = fma(r10, r5, r18)
			r18 = fma((-1.2142859575700036), r21, 1)
			r21 = (r3 >= 0.88999998569488525)
			r10 = (r21 and 1.0 or 0.0)
			r21 = (0.0 - r7)
			r27 = fma(r12, r21, r12)
			r21 = fma(r16, r5, r23)
			r23 = fma((-3.4285719151400067), r22, 0.82999998331069946)
			r16 = (r3 >= 0.95999997854232788)
			r12 = (r16 and 1.0 or 0.0)
			r16 = fma(r15, r5, r1)
			r1 = A.ScaleAttr[2]
			r15 = (0.0 - r10)
			r5 = fma(r7, r15, r7)
			r7 = fma(r8, r27, r26)
			r26 = fma(r20, r27, r21)
			r21 = fma((-3.4285719151400067), r22, 0.82999998331069946)
			r22 = (r3 >= 1)
			r20 = (r22 and 1.0 or 0.0)
			r22 = (0.0 - r12)
			r8 = fma(r10, r22, r10)
			r10 = (r3 + (-0.95999997854232788))
			r3 = fma(r2, r5, r7)
			r7 = fma(r18, r5, r26)
			r18 = fma(r11, r27, r16)
			r27 = (0.0 - r20)
			r11 = fma(r12, r27, r12)
			K[9] = (r14 + r17)
			r17 = fma((-14.749991431836909), r10, 0.5899999737739563)
			r14 = fma(r21, r8, r3)
			r21 = fma(r25, r8, r7)
			r7 = fma((-14.749991431836909), r10, 0.5899999737739563)
			r25 = fma(r19, r5, r18)
			r5 = A.ScaleAttr[3]
			r18 = fma((-14.749991431836909), r10, 0.5899999737739563)
			K[7] = (r6 + r9)
			r9 = fma(r17, r11, r14)
			r14 = (0.0 - W[17][1])
			r17 = (K[9] + r14)
			r14 = fma(r7, r11, r21)
			r21 = fma(r23, r8, r25)
			K[10] = (r24 + r13)
			r13 = fma(r20, 0, r9)
			r9 = (0.0 - W[17][2])
			r24 = (K[7] + r9)
			r9 = fma(r20, 0, r14)
			r14 = fma(r18, r11, r21)
			r18 = (r17 * r17)
			r17 = (r4 * r13)
			r4 = (r9 * r1)
			r9 = fma(r20, 0, r14)
			r20 = fma(r24, r24, r18)
			r24 = (0.0 - W[17][3])
			r18 = (K[10] + r24)
			K[11] = (r17 * D[3][2])
			K[13] = (r4 * D[3][3])
			r4 = (r9 * r5)
			r5 = fma(r18, r18, r20)
			r20 = sqrt(r5)
			K[12] = (r4 * D[3][4])
			r4 = mn(r20, 2)
			K[8] = (r4 * 0.5)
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[11] * r8)
			r8 = (K[13] * r5)
			r5 = (r6 * W[12][1])
			r9 = (r6 * W[13][1])
			r10 = (K[12] * r7)
			r7 = (r6 * W[14][1])
			r6 = fma(r8, W[12][2], r5)
			r5 = fma(r8, W[13][2], r9)
			r9 = fma(r8, W[14][2], r7)
			r7 = fma(r10, W[12][3], r6)
			r6 = fma(r10, W[13][3], r5)
			r5 = fma(r10, W[14][3], r9)
			r10 = (r7 + W[12][4])
			r7 = (r6 + W[13][4])
			r6 = (r5 + W[14][4])
			r5 = fma(K[8], r10, K[9])
			r10 = fma(K[8], r7, K[7])
			r7 = fma(K[8], r6, K[10])
			r6 = (r5 * W[11][1])
			r9 = (r5 * W[9][1])
			r8 = (r5 * W[10][1])
			r11 = (r5 * W[8][1])
			r5 = fma(r10, W[11][2], r6)
			r6 = fma(r10, W[9][2], r9)
			r9 = fma(r10, W[10][2], r8)
			r8 = fma(r10, W[8][2], r11)
			r10 = fma(r7, W[11][3], r5)
			r5 = fma(r7, W[9][3], r6)
			r6 = fma(r7, W[10][3], r9)
			r9 = fma(r7, W[8][3], r8)
			r7 = (r10 + W[11][4])
			r10 = (r5 + W[9][4])
			r5 = (r6 + W[10][4])
			r6 = (r9 + W[8][4])
			r3 = r6
			r4 = r10
			r1 = r5
			r2 = r7
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

