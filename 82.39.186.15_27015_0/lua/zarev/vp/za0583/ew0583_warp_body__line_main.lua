-- oink.industries
-- lua source: lua/zarev/vp/za0583/ew0583_warp_body__line_main.lua
local H = ...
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
			r19 = ((-0.014499555797527194) * r2)
			r20 = exp2(r19)
			r19 = fma((-99.499256401085219), r20, 99.499256401085219)
			r20 = (0.0 - r19)
			r19 = (r20 + r2)
			r20 = (r19 * 100.00009536752259)
			r19 = (r20 * 0)
			r20 = (r19 * 0)
			r21 = (r19 * (-1))
			r22 = (r19 * 0)
			r19 = ((-0.014499555797527194) * r2)
			r2 = exp2(r19)
			r19 = fma(r2, (-100.00009536752259), 100.00009536752259)
			r2 = fma(r19, r6, r20)
			r20 = fma(r19, r7, r21)
			r21 = fma(r19, r8, r22)
			r22 = (r1 * (-0.014499555797527194))
			r19 = exp2(r22)
			r22 = fma((-99.499256401085219), r19, 99.499256401085219)
			r19 = (0.0 - r22)
			r22 = (r1 + r19)
			r19 = (r22 * 100.00009536752259)
			r22 = (r19 * 0)
			r19 = (r22 * 0)
			r23 = (r22 * (-1))
			r24 = (r22 * 0)
			r22 = (r1 * (-0.014499555797527194))
			r1 = exp2(r22)
			r22 = fma(r1, (-100.00009536752259), 100.00009536752259)
			r1 = fma(r22, r7, r23)
			r23 = fma(r22, r8, r24)
			r24 = fma(r22, r6, r19)
			r19 = r24
			r24 = r1
			r1 = r23
			if r9 then
				r9 = (r6 * r6)
				r23 = fma(r7, r7, r9)
				r9 = fma(r8, r8, r23)
				r23 = rsq(r9)
				r9 = (r23 * r6)
				r6 = (r23 * r7)
				r7 = (r23 * r8)
				r23 = fma(r9, (-0.0010000000474974513), r2)
				r9 = fma(r6, (-0.0010000000474974513), r20)
				r6 = fma(r7, (-0.0010000000474974513), r21)
				r19 = r23
				r24 = r9
				r1 = r6
			end
			r6 = (0.0 - r19)
			r19 = (r2 + r6)
			r6 = A.LocalPosAttr[1]
			r9 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r7 = (0.0 - r24)
			r24 = (r20 + r7)
			r7 = (0.0 - r1)
			r1 = (r21 + r7)
			r7 = (r19 * r13)
			r8 = (r19 * r16)
			r22 = fma(r24, r14, r7)
			r7 = (r19 * r10)
			r19 = fma(r24, r17, r8)
			r8 = fma(r1, r15, r22)
			r22 = fma(r24, r11, r7)
			r24 = fma(r1, r18, r19)
			r19 = (0.0 + r8)
			r8 = fma(r2, r5, r6)
			r6 = A.EmtMat0Attr[4]
			r7 = fma(r1, r12, r22)
			r1 = (0.0 + r24)
			r24 = fma(r20, r5, r9)
			r9 = A.EmtMat1Attr[4]
			r22 = (r19 * r19)
			r25 = (r8 * r13)
			r26 = (0.0 + r7)
			r7 = fma(r21, r5, r23)
			r23 = A.EmtMat2Attr[4]
			r5 = (r8 * r16)
			r27 = fma(r1, r1, r22)
			r22 = fma(r24, r14, r25)
			r25 = (r8 * r10)
			r8 = fma(r24, r17, r5)
			r5 = fma(r26, r26, r27)
			r27 = fma(r7, r15, r22)
			r22 = sqrt(r5)
			r5 = fma(r24, r11, r25)
			r25 = fma(r7, r18, r8)
			K[15] = (r27 + r6)
			r27 = fma(r7, r12, r5)
			K[10] = (r25 + r9)
			r9 = (0.0 - W[17][1])
			r25 = (K[15] + r9)
			r9 = (r22 < 0.0010000000474974513)
			K[7] = (r27 + r23)
			r23 = (0.0 - W[17][2])
			r27 = (K[10] + r23)
			r23 = (r25 * r25)
			r22 = (0.0 - W[17][3])
			r7 = (K[7] + r22)
			r22 = fma(r27, r27, r23)
			r23 = r19
			r19 = r1
			r1 = r26
			if r9 then
				r9 = (r2 * r10)
				r10 = (r2 * r16)
				r16 = (r2 * r13)
				r13 = fma(r20, r11, r9)
				r11 = fma(r20, r17, r10)
				r17 = fma(r20, r14, r16)
				r16 = fma(r21, r12, r13)
				r12 = fma(r21, r18, r11)
				r18 = fma(r21, r15, r17)
				r15 = (0.0 + r16)
				r16 = (0.0 + r12)
				r12 = (0.0 + r18)
				r23 = r12
				r19 = r16
				r1 = r15
			end
			r15 = fma(r7, r7, r22)
			r22 = (r23 * r23)
			r16 = rsq(r15)
			r15 = (r3 >= 0)
			r12 = (r15 and 1.0 or 0.0)
			r15 = (r3 + 0)
			r18 = fma(r19, r19, r22)
			r22 = (r3 >= 1)
			r3 = (r22 and 1.0 or 0.0)
			r22 = fma(r1, r1, r18)
			r18 = (0.0 - r16)
			K[18] = (r25 * r18)
			r18 = rsq(r22)
			r22 = (0.0 - r16)
			K[20] = (r27 * r22)
			r22 = fma(r15, 0, 1)
			r21 = fma(r12, (-1), 1)
			r17 = (0.0 - r16)
			K[24] = (r7 * r17)
			r17 = fma(K[18], 0, r25)
			r25 = fma(r12, (-1), 1)
			r11 = fma(K[20], 0, r27)
			r27 = fma(r12, (-1), 1)
			r13 = fma(r15, 1.5, 1)
			r20 = fma(r15, 0, 1)
			r15 = (r17 * r17)
			r17 = A.ScaleAttr[2]
			K[14] = (r18 * r19)
			r19 = (0.0 - r3)
			r14 = fma(r12, r19, r12)
			r12 = A.ScaleAttr[3]
			K[21] = (r18 * r1)
			r1 = fma(r11, r11, r15)
			r15 = (0.0 - W[16][3])
			r11 = (K[14] * r15)
			r15 = fma(K[24], 0, r7)
			K[17] = (r18 * r23)
			r18 = fma(r22, r14, r21)
			r22 = (0.0 - W[16][1])
			r21 = (K[21] * r22)
			r22 = fma(r13, r14, r25)
			r25 = (0.0 - W[16][2])
			r13 = (0.0 - r11)
			r11 = fma(K[21], r25, r13)
			r25 = fma(r20, r14, r27)
			r27 = fma(r15, r15, r1)
			r1 = (0.0 - W[16][2])
			r15 = (K[17] * r1)
			r1 = sqrt(r27)
			r27 = (0.0 - W[16][3])
			r20 = (0.0 - r21)
			r21 = fma(K[17], r27, r20)
			r20 = (r11 * r11)
			r27 = fma(r3, 2.5, r22)
			r22 = fma(r3, 1, r18)
			r18 = fma(r3, 1, r25)
			r25 = (0.0 - W[16][1])
			r3 = (0.0 - r15)
			r15 = fma(K[14], r25, r3)
			r25 = fma(r21, r21, r20)
			r20 = (r27 * r17)
			r27 = (r4 * r22)
			r4 = (r18 * r12)
			r18 = (r16 * r1)
			r1 = fma(r15, r15, r25)
			r25 = (r20 * D[3][3])
			r20 = rsq(r1)
			r1 = (r27 * D[3][2])
			r27 = (r4 * D[3][4])
			K[23] = (r25 * r18)
			K[22] = (r1 * r18)
			K[11] = (r15 * r20)
			K[13] = (r27 * r18)
			K[12] = (r21 * r20)
			K[9] = (r11 * r20)
			r20 = (K[14] * K[11])
			r11 = (K[21] * K[9])
			r21 = (0.0 - r20)
			K[19] = fma(K[21], K[12], r21)
			r21 = (K[17] * K[12])
			r20 = (0.0 - r11)
			K[16] = fma(K[17], K[11], r20)
			r20 = (0.0 - r21)
			K[8] = fma(K[14], K[9], r20)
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
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (r8 * K[23])
			r8 = (r6 * K[22])
			r6 = (K[17] * r5)
			r9 = (K[13] * r7)
			r7 = (K[14] * r5)
			r10 = fma(K[9], r8, r6)
			r6 = (K[21] * r5)
			r5 = fma(K[12], r8, r7)
			r7 = fma(K[19], r9, r10)
			r10 = fma(K[11], r8, r6)
			r8 = fma(K[16], r9, r5)
			r5 = (K[15] + r7)
			r7 = fma(K[8], r9, r10)
			r10 = (K[10] + r8)
			r8 = fma(K[18], 0, r5)
			r5 = (K[7] + r7)
			r7 = fma(K[20], 0, r10)
			r10 = (0.0 + r8)
			r8 = fma(K[24], 0, r5)
			r5 = (0.0 + r7)
			r7 = (r10 * W[11][1])
			r9 = (r10 * W[10][1])
			r6 = (r10 * W[9][1])
			r11 = (r10 * W[8][1])
			r10 = (0.0 + r8)
			r8 = fma(r5, W[11][2], r7)
			r7 = fma(r5, W[10][2], r9)
			r9 = fma(r5, W[9][2], r6)
			r6 = fma(r5, W[8][2], r11)
			r11 = fma(r10, W[11][3], r8)
			r8 = fma(r10, W[10][3], r7)
			r7 = fma(r10, W[9][3], r9)
			r9 = fma(r10, W[8][3], r6)
			r10 = (r11 + W[11][4])
			r11 = (r8 + W[10][4])
			r8 = (r7 + W[9][4])
			r7 = (r9 + W[8][4])
			r2 = r7
			r4 = r8
			r1 = r11
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

