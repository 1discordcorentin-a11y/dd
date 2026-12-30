-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_bullet__happa_lit.lua
local H = ...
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33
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
			r20 = A.RandomAttr[2]
			r21 = A.RandomAttr[3]
			r22 = (r5 * r8)
			r8 = (r3 + (-0.89999997615814209))
			r23 = (r3 >= 0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r5 * r12)
			r12 = fma(r2, r9, r22)
			r22 = (r5 * r16)
			r16 = fma(r2, r13, r23)
			r23 = fma(r7, r10, r12)
			r12 = fma(r2, r17, r22)
			r22 = fma(r7, r14, r16)
			r16 = (r4 * 2.0)
			r14 = (r4 + r20)
			r17 = fma(r7, r18, r12)
			r7 = (r20 + r21)
			r12 = (r4 + r21)
			r18 = floor(r16)
			r16 = fma(r14, 0.5, (-0.5))
			r14 = fma(r7, 0.5, (-0.5))
			r7 = fma(r12, 0.5, (-0.5))
			K[15] = (r17 + r19)
			r17 = (r16 * 0.17453292012214661)
			r16 = (r18 < 0.0)
			r19 = (r16 and 1.0 or 0.0)
			r16 = (r14 * 0.34906584024429321)
			r14 = (r18 > 0.0)
			r18 = (r14 and 1.0 or 0.0)
			r14 = (r3 + 0)
			r12 = (r3 + (-0.10000000149011612))
			r2 = fma(9.9999998509883898, r14, 0)
			r10 = fma(9.9999998509883898, r14, 0)
			r13 = fma(9.9999998509883898, r14, 0)
			r14 = (r20 * 2.0)
			r5 = floor(r14)
			r14 = (0.0 - r19)
			r19 = (r14 + r18)
			r18 = fma(r12, 0, 1)
			r14 = fma(r12, 0, 1)
			r9 = fma(r12, 0, 1)
			r12 = (r21 * 2.0)
			r25 = floor(r12)
			r12 = (r3 >= 0.10000000149011612)
			r26 = (r12 and 1.0 or 0.0)
			r12 = fma(r24, 0, 0)
			r27 = fma(r8, (-9.9999976158147774), 1)
			r28 = fma(r8, (-9.9999976158147774), 1)
			r29 = (r5 < 0.0)
			r30 = (r29 and 1.0 or 0.0)
			r29 = fma(r8, (-9.9999976158147774), 1)
			r8 = (r7 * 0.17453292012214661)
			K[14] = (r23 + r11)
			r11 = (r5 > 0.0)
			r5 = (r11 and 1.0 or 0.0)
			r11 = fma(r24, 0, 0)
			r23 = fma(r24, 0, 0)
			r7 = (0.0 - r26)
			r31 = fma(r24, r7, r24)
			r7 = (r25 < 0.0)
			r24 = (r7 and 1.0 or 0.0)
			r7 = (0.0 - r30)
			r30 = (r7 + r5)
			r5 = (r25 > 0.0)
			r25 = (r5 and 1.0 or 0.0)
			r5 = fma(r10, r31, r11)
			r10 = A.InitRotateAttr[1]
			r11 = A.InitRotateAttr[2]
			r7 = A.InitRotateAttr[3]
			r32 = (r3 >= 0.89999997615814209)
			r33 = (r32 and 1.0 or 0.0)
			r32 = fma(r13, r31, r23)
			r23 = fma(r2, r31, r12)
			r12 = (0.0 - r24)
			r24 = (r12 + r25)
			K[10] = (r22 + r15)
			r15 = (r3 >= 1)
			r3 = (r15 and 1.0 or 0.0)
			r15 = (0.0 - r33)
			r22 = fma(r26, r15, r26)
			r26 = (r24 * 0)
			r24 = (0.0 - r3)
			r15 = fma(r33, r24, r33)
			r24 = A.ScaleAttr[2]
			r33 = fma(r17, 2.0, 0)
			r17 = fma(r16, 2.0, 0)
			r16 = fma(r8, 2.0, 0)
			r8 = fma(r14, r22, r5)
			r5 = (r30 * 0)
			r30 = (r19 * 0)
			r19 = fma(r9, r22, r32)
			r9 = fma(r18, r22, r23)
			r18 = fma(r28, r15, r8)
			r8 = (r5 * r10)
			r28 = (r30 * r7)
			r22 = (r26 * r11)
			r23 = fma(r27, r15, r9)
			r27 = (r33 * r5)
			r5 = (r17 * r26)
			r26 = fma(r8, (-2.0), r10)
			r10 = A.ScaleAttr[3]
			r8 = fma(r28, (-2.0), r7)
			r28 = fma(r22, (-2.0), r11)
			r22 = (r4 + (-0.5))
			r4 = (r20 + (-0.5))
			r20 = (r16 * r30)
			r30 = (r21 + (-0.5))
			r21 = fma(r27, (-2.0), r33)
			r33 = fma(r22, 6.2831854820251465, r26)
			r22 = fma(r5, (-2.0), r17)
			r17 = fma(r4, 6.2831854820251465, r28)
			r4 = fma(r29, r15, r19)
			r15 = fma(r20, (-2.0), r16)
			r16 = fma(r30, 6.2831854820251465, r8)
			r30 = fma(r3, 0, r18)
			r18 = fma(r21, r1, r33)
			r33 = fma(r22, r1, r17)
			r17 = fma(r3, 0, r23)
			r23 = fma(r3, 0, r4)
			r3 = fma(r15, r1, r16)
			r16 = (r30 * r24)
			r24 = sin(r18)
			r30 = (r6 * r17)
			r17 = cos(r33)
			r6 = sin(r33)
			r33 = (r23 * r10)
			r23 = cos(r18)
			K[20] = (r16 * D[3][3])
			r16 = cos(r3)
			K[7] = sin(r3)
			K[8] = (r30 * D[3][2])
			K[9] = (r33 * D[3][4])
			r33 = (r24 * r17)
			r30 = (r23 * r17)
			r3 = (r23 * r6)
			r18 = (r24 * r6)
			K[21] = (r16 * r23)
			K[17] = (r16 * r24)
			K[16] = (r16 * r17)
			K[13] = (r16 * r6)
			K[12] = fma(K[7], r30, r18)
			K[11] = fma(K[7], r18, r30)
			r18 = (0.0 - r3)
			K[19] = fma(K[7], r33, r18)
			r18 = (0.0 - r33)
			K[18] = fma(K[7], r3, r18)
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
			r6 = (K[20] * r5)
			r5 = (K[8] * r8)
			r8 = (K[9] * r7)
			r7 = (0.0 - r6)
			r9 = (K[7] * r7)
			r7 = (K[21] * r6)
			r10 = (K[17] * r6)
			r6 = fma(K[16], r5, r9)
			r9 = fma(K[12], r5, r7)
			r7 = fma(K[19], r5, r10)
			r10 = fma(K[13], r8, r6)
			r6 = fma(K[18], r8, r9)
			r9 = (r10 * W[12][1])
			r5 = fma(K[11], r8, r7)
			r7 = fma(r6, W[12][2], r9)
			r9 = (r10 * W[13][1])
			r8 = (r10 * W[14][1])
			r10 = fma(r5, W[12][3], r7)
			r7 = fma(r6, W[13][2], r9)
			r9 = fma(r6, W[14][2], r8)
			r6 = (r10 + W[12][4])
			r10 = fma(r5, W[13][3], r7)
			r7 = fma(r5, W[14][3], r9)
			r5 = (K[15] + r6)
			r6 = (r10 + W[13][4])
			r10 = (r7 + W[14][4])
			r7 = (r5 * W[11][1])
			r9 = (K[10] + r6)
			r6 = (r5 * W[10][1])
			r8 = (r5 * W[8][1])
			r11 = (r5 * W[9][1])
			r5 = (K[14] + r10)
			r10 = fma(r9, W[11][2], r7)
			r7 = fma(r9, W[10][2], r6)
			r6 = fma(r9, W[8][2], r8)
			r8 = fma(r9, W[9][2], r11)
			r11 = fma(r5, W[11][3], r10)
			r10 = fma(r5, W[10][3], r7)
			r7 = fma(r5, W[8][3], r6)
			r6 = fma(r5, W[9][3], r8)
			r5 = (r11 + W[11][4])
			r11 = (r10 + W[10][4])
			r10 = (r7 + W[8][4])
			r7 = (r6 + W[9][4])
			r3 = r10
			r4 = r7
			r1 = r11
			r2 = r5
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

