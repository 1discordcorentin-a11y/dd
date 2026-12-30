-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_charge__happa_lit.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local sin = H.sin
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
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r8 = A.EmtMat2Attr[1]
			r9 = A.EmtMat2Attr[2]
			r10 = A.EmtMat2Attr[3]
			r11 = A.EmtMat2Attr[4]
			r12 = A.EmtMat1Attr[1]
			r13 = A.EmtMat1Attr[2]
			r14 = A.EmtMat1Attr[3]
			r15 = A.EmtMat1Attr[4]
			r16 = A.EmtMat0Attr[1]
			r17 = A.EmtMat0Attr[2]
			r18 = A.EmtMat0Attr[3]
			r19 = A.EmtMat0Attr[4]
			r20 = A.RandomAttr[3]
			r21 = A.RandomAttr[2]
			r22 = (r3 >= 0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = (r5 * r8)
			r8 = (r5 * r12)
			r12 = (r5 * r16)
			r16 = fma(r2, r9, r22)
			r22 = fma(r2, r13, r8)
			r8 = fma(r2, r17, r12)
			r12 = (r4 + r20)
			r17 = (r4 + r21)
			r2 = (r21 + r20)
			r13 = fma(r12, 0.5, (-0.5))
			r12 = fma(r7, r10, r16)
			r16 = fma(r7, r14, r22)
			r22 = fma(r17, 0.5, (-0.5))
			r17 = fma(r2, 0.5, (-0.5))
			r2 = fma(r7, r18, r8)
			r8 = (r4 * 2.0)
			K[7] = (r12 + r11)
			r11 = floor(r8)
			r8 = (r3 + 0)
			r12 = (r11 < 0.0)
			r7 = (r12 and 1.0 or 0.0)
			r12 = (r21 * 2.0)
			r18 = (r11 > 0.0)
			r11 = (r18 and 1.0 or 0.0)
			r18 = floor(r12)
			r12 = (r20 * 2.0)
			r14 = (r22 * 0.17453292012214661)
			r22 = floor(r12)
			r12 = (0.0 - r7)
			r7 = (r12 + r11)
			r12 = (r3 + (-0.10000000149011612))
			r11 = fma(9.9999998509883898, r8, 0)
			r10 = fma(9.9999998509883898, r8, 0)
			r9 = fma(9.9999998509883898, r8, 0)
			K[10] = (r16 + r15)
			r15 = (r18 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = fma(r12, 0, 1)
			r8 = (r18 > 0.0)
			r18 = (r8 and 1.0 or 0.0)
			r8 = fma(r12, 0, 1)
			r5 = (r22 < 0.0)
			r24 = (r5 and 1.0 or 0.0)
			K[22] = (r2 + r19)
			r2 = (r22 > 0.0)
			r22 = (r2 and 1.0 or 0.0)
			r2 = (0.0 - r16)
			r16 = (r2 + r18)
			r18 = (0.0 - r24)
			r24 = (r18 + r22)
			r18 = A.InitRotateAttr[1]
			r22 = A.InitRotateAttr[2]
			r2 = A.InitRotateAttr[3]
			r19 = (r17 * 0.34906584024429321)
			r17 = (r3 >= 0.10000000149011612)
			r5 = (r17 and 1.0 or 0.0)
			r17 = fma(r12, 0, 1)
			r12 = fma(r23, 0, 0)
			r25 = fma(r23, 0, 0)
			r26 = fma(r23, 0, 0)
			r27 = (r13 * 0.17453292012214661)
			r13 = (0.0 - r5)
			r28 = fma(r23, r13, r23)
			r23 = fma(r14, 2.0, 0)
			r14 = fma(r19, 2.0, 0)
			r19 = (r16 * 0)
			r16 = (r24 * 0)
			r24 = (r7 * 0)
			r7 = fma(r27, 2.0, 0)
			r27 = (r3 >= 0.89999997615814209)
			r3 = (r27 and 1.0 or 0.0)
			r27 = fma(r11, r28, r26)
			r26 = fma(r9, r28, r25)
			r25 = (r23 * r19)
			r9 = (r14 * r16)
			r11 = (r24 * r2)
			r13 = (r19 * r18)
			r19 = fma(r10, r28, r12)
			r12 = (0.0 - r3)
			r28 = fma(r5, r12, r5)
			r12 = (0.0 - W[17][1])
			r5 = (K[22] + r12)
			r12 = (r16 * r22)
			r16 = fma(r9, (-2.0), r14)
			r9 = fma(r11, (-2.0), r2)
			r11 = A.ScaleAttr[3]
			r2 = fma(r13, (-2.0), r18)
			r18 = A.ScaleAttr[2]
			r13 = fma(r15, r28, r19)
			r15 = (r7 * r24)
			r24 = (r5 * r5)
			r5 = fma(r8, r28, r26)
			r26 = fma(r17, r28, r27)
			r27 = (r20 + (-0.5))
			r20 = (r4 + (-0.5))
			r4 = fma(r12, (-2.0), r22)
			r22 = (0.0 - W[17][2])
			r12 = (K[10] + r22)
			r22 = (r21 + (-0.5))
			r21 = fma(r15, (-2.0), r7)
			r15 = fma(r27, 6.2831854820251465, r9)
			r27 = fma(r20, 6.2831854820251465, r2)
			r2 = fma(r25, (-2.0), r23)
			r25 = fma(r12, r12, r24)
			r12 = fma(r22, 6.2831854820251465, r4)
			r22 = (0.0 - W[17][3])
			r4 = (K[7] + r22)
			r22 = fma(r21, r1, r15)
			r15 = fma(r3, 1, r5)
			r5 = fma(r2, r1, r27)
			r27 = fma(r3, 1, r13)
			r13 = fma(r16, r1, r12)
			r12 = fma(r4, r4, r25)
			r25 = fma(r3, 1, r26)
			r26 = sqrt(r12)
			r12 = cos(r22)
			K[17] = sin(r22)
			r22 = (r15 * r11)
			r11 = sin(r5)
			r15 = (r27 * r18)
			r27 = cos(r5)
			r5 = (r6 * r25)
			r6 = cos(r13)
			r25 = sin(r13)
			K[11] = (r15 * D[3][3])
			K[12] = (r5 * D[3][2])
			K[14] = (r22 * D[3][4])
			r22 = mx(r26, 100)
			r26 = (r27 * r6)
			K[16] = (r22 * 0.01)
			r22 = (r11 * r25)
			K[21] = (r12 * r6)
			r5 = (r11 * r6)
			r6 = (r27 * r25)
			K[8] = (r12 * r27)
			K[9] = fma(K[17], r26, r22)
			K[19] = fma(K[17], r22, r26)
			K[13] = (r12 * r11)
			r11 = (0.0 - r6)
			K[15] = fma(K[17], r5, r11)
			r11 = (0.0 - r5)
			K[20] = fma(K[17], r6, r11)
			K[18] = (r12 * r25)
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[11] * r8)
			r8 = (K[12] * r6)
			r6 = (K[14] * r7)
			r7 = (0.0 - r5)
			r9 = (K[17] * r7)
			r7 = (K[8] * r5)
			r10 = fma(K[21], r8, r9)
			r9 = (K[13] * r5)
			r5 = fma(K[9], r8, r7)
			r7 = fma(K[18], r6, r10)
			r10 = fma(K[15], r8, r9)
			r9 = fma(K[20], r6, r5)
			r5 = (r7 * W[12][1])
			r8 = fma(K[19], r6, r10)
			r6 = fma(r9, W[12][2], r5)
			r5 = (r7 * W[13][1])
			r10 = (r7 * W[14][1])
			r7 = fma(r8, W[12][3], r6)
			r6 = fma(r9, W[13][2], r5)
			r5 = fma(r9, W[14][2], r10)
			r10 = (r7 + W[12][4])
			r7 = fma(r8, W[13][3], r6)
			r6 = fma(r8, W[14][3], r5)
			r5 = fma(r10, K[16], K[22])
			r10 = (r7 + W[13][4])
			r7 = (r6 + W[14][4])
			r6 = fma(r10, K[16], K[10])
			r10 = (r5 * W[11][1])
			r8 = (r5 * W[10][1])
			r9 = (r5 * W[8][1])
			r11 = (r5 * W[9][1])
			r5 = fma(r7, K[16], K[7])
			r7 = fma(r6, W[11][2], r10)
			r10 = fma(r6, W[10][2], r8)
			r8 = fma(r6, W[8][2], r9)
			r9 = fma(r6, W[9][2], r11)
			r6 = fma(r5, W[11][3], r7)
			r7 = fma(r5, W[10][3], r10)
			r10 = fma(r5, W[8][3], r8)
			r8 = fma(r5, W[9][3], r9)
			r5 = (r6 + W[11][4])
			r6 = (r7 + W[10][4])
			r7 = (r10 + W[8][4])
			r10 = (r8 + W[9][4])
			r3 = r7
			r4 = r10
			r1 = r6
			r2 = r5
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

