-- oink.industries
-- lua source: lua/zarev/vp/za0583/ew0583_warp_body__line_random.lua
local H = ...
local band = H.band
local clamp = H.clamp
local exp2 = H.exp2
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r5 = A.ScaleAttr[4]
			r2 = (r1 + D[2][4])
			r6 = A.LocalVecAttr[1]
			r7 = A.LocalVecAttr[2]
			r8 = A.LocalVecAttr[3]
			r9 = (r1 < 0.0010000000474974513)
			r10 = A.EmtMat2Attr[1]
			r11 = A.EmtMat2Attr[2]
			r12 = A.EmtMat2Attr[3]
			r13 = A.EmtMat0Attr[1]
			r14 = A.EmtMat0Attr[2]
			r15 = A.EmtMat0Attr[3]
			r16 = A.EmtMat1Attr[1]
			r17 = A.EmtMat1Attr[2]
			r18 = A.EmtMat1Attr[3]
			r19 = A.LocalPosAttr[1]
			r20 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			r22 = ((-0.014499555797527194) * r2)
			r23 = exp2(r22)
			r22 = fma((-99.499256401085219), r23, 99.499256401085219)
			r23 = (0.0 - r22)
			r22 = (r23 + r2)
			r23 = (r22 * 100.00009536752259)
			r22 = (r23 * 0)
			r23 = (r22 * 0)
			r24 = (r22 * (-1))
			r25 = (r22 * 0)
			r22 = ((-0.014499555797527194) * r2)
			r2 = exp2(r22)
			r22 = fma(r2, (-100.00009536752259), 100.00009536752259)
			r2 = fma(r22, r7, r24)
			r24 = fma(r22, r8, r25)
			r25 = fma(r22, r6, r23)
			r23 = (r1 * (-0.014499555797527194))
			r22 = exp2(r23)
			r23 = fma((-99.499256401085219), r22, 99.499256401085219)
			r22 = (0.0 - r23)
			r23 = (r1 + r22)
			r22 = (r23 * 100.00009536752259)
			r23 = (r22 * 0)
			r22 = (r23 * 0)
			r26 = (r23 * (-1))
			r27 = (r23 * 0)
			r23 = (r1 * (-0.014499555797527194))
			r1 = exp2(r23)
			r23 = fma(r1, (-100.00009536752259), 100.00009536752259)
			r1 = fma(r23, r7, r26)
			r26 = fma(r23, r8, r27)
			r27 = fma(r23, r6, r22)
			r23 = r27
			r27 = r1
			r1 = r26
			if r9 then
				r9 = (r6 * r6)
				r26 = fma(r7, r7, r9)
				r9 = fma(r8, r8, r26)
				r26 = rsq(r9)
				r9 = (r26 * r6)
				r6 = (r26 * r7)
				r7 = (r26 * r8)
				r8 = fma(r9, (-0.0010000000474974513), r25)
				r9 = fma(r6, (-0.0010000000474974513), r2)
				r6 = fma(r7, (-0.0010000000474974513), r24)
				r23 = r8
				r27 = r9
				r1 = r6
			end
			r6 = (0.0 - r23)
			r23 = (r25 + r6)
			r6 = A.EmtMat0Attr[4]
			r9 = (0.0 - r27)
			r27 = (r2 + r9)
			r9 = fma(r25, r5, r19)
			r19 = A.EmtMat2Attr[4]
			r8 = fma(r2, r5, r20)
			r20 = A.EmtMat1Attr[4]
			r7 = (r23 * r13)
			r26 = (0.0 - r1)
			r1 = (r24 + r26)
			r26 = (r23 * r16)
			r22 = fma(r24, r5, r21)
			r21 = (r9 * r16)
			r5 = (r23 * r10)
			r23 = fma(r27, r14, r7)
			r7 = (r9 * r13)
			r28 = fma(r27, r17, r26)
			r26 = (r9 * r10)
			r9 = fma(r8, r17, r21)
			r21 = fma(r27, r11, r5)
			r27 = fma(r1, r15, r23)
			r23 = fma(r8, r14, r7)
			r7 = fma(r1, r18, r28)
			r28 = fma(r8, r11, r26)
			r26 = fma(r22, r18, r9)
			r9 = fma(r1, r12, r21)
			r1 = (0.0 + r27)
			r27 = fma(r22, r15, r23)
			r23 = (0.0 + r7)
			r7 = fma(r22, r12, r28)
			K[8] = (r26 + r20)
			r26 = (r1 * r1)
			r20 = (0.0 + r9)
			K[13] = (r27 + r6)
			K[9] = (r7 + r19)
			r19 = (0.0 - W[17][2])
			r7 = (K[8] + r19)
			r19 = fma(r23, r23, r26)
			r26 = (0.0 - W[17][1])
			r27 = (K[13] + r26)
			r26 = fma(r20, r20, r19)
			r19 = (0.0 - W[17][3])
			r6 = (K[9] + r19)
			r19 = sqrt(r26)
			r26 = (r27 * r27)
			r9 = fma(r7, r7, r26)
			r26 = (r19 < 0.0010000000474974513)
			r19 = fma(r6, r6, r9)
			r9 = rsq(r19)
			r19 = r1
			r1 = r23
			r23 = r20
			if r26 then
				r26 = (r25 * r10)
				r10 = (r25 * r16)
				r16 = (r25 * r13)
				r25 = fma(r2, r11, r26)
				r11 = fma(r2, r17, r10)
				r10 = fma(r2, r14, r16)
				r14 = fma(r24, r12, r25)
				r12 = fma(r24, r18, r11)
				r18 = fma(r24, r15, r10)
				r10 = (0.0 + r14)
				r14 = (0.0 + r12)
				r12 = (0.0 + r18)
				r19 = r12
				r1 = r14
				r23 = r10
			end
			r10 = (r19 * r19)
			r14 = (0.0 - r9)
			K[11] = (r27 * r14)
			r14 = (r3 >= 0)
			r12 = (r14 and 1.0 or 0.0)
			r14 = fma(r1, r1, r10)
			r10 = (0.0 - r9)
			K[10] = (r7 * r10)
			r10 = fma(K[11], 0, r27)
			r27 = (r3 + 0)
			r18 = fma(r23, r23, r14)
			r14 = rsq(r18)
			r18 = fma(K[10], 0, r7)
			r7 = (r10 * r10)
			r10 = (0.0 - r9)
			K[17] = (r6 * r10)
			r10 = A.ScaleAttr[2]
			r24 = (r3 >= 1)
			r3 = (r24 and 1.0 or 0.0)
			r24 = fma(r12, (-1), 1)
			r15 = fma(r18, r18, r7)
			r18 = fma(K[17], 0, r6)
			r6 = fma(r27, 1.5, 1)
			r7 = fma(r27, 0, 1)
			r27 = (0.0 - r3)
			r11 = fma(r12, r27, r12)
			K[20] = (r14 * r1)
			r1 = fma(r12, (-1), 1)
			r12 = fma(r18, r18, r15)
			K[15] = (r14 * r23)
			K[16] = (r14 * r19)
			r19 = fma(r6, r11, r24)
			r24 = (0.0 - W[16][3])
			r6 = (K[20] * r24)
			r24 = fma(r7, r11, r1)
			r1 = sqrt(r12)
			r12 = (0.0 - W[16][1])
			r7 = (K[15] * r12)
			r12 = (0.0 - W[16][2])
			r11 = (0.0 - r6)
			r6 = fma(K[15], r12, r11)
			r12 = fma(r3, 2.5, r19)
			r19 = fma(r3, 1, r24)
			r3 = (0.0 - W[16][3])
			r24 = (0.0 - r7)
			r7 = fma(K[16], r3, r24)
			r3 = (0.0 - W[16][2])
			r24 = (K[16] * r3)
			r3 = (r6 * r6)
			r11 = (r12 * r10)
			r12 = (r9 * r1)
			r9 = (r4 * r19)
			r19 = (0.0 - W[16][1])
			r4 = (0.0 - r24)
			r24 = fma(K[20], r19, r4)
			r4 = fma(r7, r7, r3)
			r3 = (r11 * D[3][3])
			r11 = (r9 * D[3][2])
			r9 = fma(r24, r24, r4)
			K[12] = (r3 * r12)
			r3 = rsq(r9)
			K[14] = (r11 * r12)
			K[7] = (r6 * r3)
			K[19] = (r7 * r3)
			K[18] = (r24 * r3)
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
			r3 = 1
			r4 = 0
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
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0, r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[12] * r5)
			r5 = (K[14] * r9)
			r9 = (K[16] * r8)
			r7 = (K[20] * r8)
			r6 = (K[15] * r8)
			r8 = fma(r5, K[7], r9)
			r9 = fma(r5, K[19], r7)
			r7 = fma(r5, K[18], r6)
			r6 = (K[13] + r8)
			r8 = (K[8] + r9)
			r9 = (K[9] + r7)
			r7 = fma(K[11], 0, r6)
			r6 = fma(K[10], 0, r8)
			r8 = fma(K[17], 0, r9)
			r9 = (0.0 + r7)
			r7 = (0.0 + r6)
			r6 = (0.0 + r8)
			r8 = (r9 * W[11][1])
			r5 = (r9 * W[10][1])
			r10 = (r9 * W[9][1])
			r11 = (r9 * W[8][1])
			r9 = fma(r7, W[11][2], r8)
			r8 = fma(r7, W[10][2], r5)
			r5 = fma(r7, W[9][2], r10)
			r10 = fma(r7, W[8][2], r11)
			r7 = fma(r6, W[11][3], r9)
			r9 = fma(r6, W[10][3], r8)
			r8 = fma(r6, W[9][3], r5)
			r5 = fma(r6, W[8][3], r10)
			r6 = (r7 + W[11][4])
			r7 = (r9 + W[10][4])
			r9 = (r8 + W[9][4])
			r8 = (r5 + W[8][4])
			r2 = r8
			r4 = r9
			r1 = r7
			r3 = r6
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

