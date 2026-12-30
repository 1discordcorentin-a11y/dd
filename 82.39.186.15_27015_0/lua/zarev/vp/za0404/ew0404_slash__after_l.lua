-- oink.industries
-- lua source: lua/zarev/vp/za0404/ew0404_slash__after_l.lua
local H = ...
local clamp = H.clamp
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			r4 = A.EmtMat0Attr[3]
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat1Attr[3]
			r6 = A.EmtMat1Attr[2]
			r7 = A.EmtMat2Attr[3]
			r8 = A.EmtMat2Attr[2]
			r9 = (r4 * r4)
			r10 = A.RandomAttr[1]
			r11 = (r2 * r2)
			r12 = fma(r5, r5, r9)
			r9 = fma(r6, r6, r11)
			r11 = fma(r7, r7, r12)
			r12 = sqrt(r11)
			r13 = fma(r8, r8, r9)
			r9 = sqrt(r13)
			r14 = mn(0.0, r10)
			r10 = (r14 + (-0.0))
			r14 = clamp(r10, 0.0, 1.0)
			r10 = (r12 > 0.0)
			r12 = (r9 > 0.0)
			r9 = A.ScaleAttr[1]
			if r10 then
				r15 = rsq(r11)
				r11 = r15
			else
				r11 = 0
			end
			r15 = r11
			if r12 then
				r11 = rsq(r13)
				r13 = r11
			else
				r13 = 0
			end
			if (not r10) then
				r15 = 0
			end
			r11 = r15
			if r10 then
				r16 = (r15 * r7)
				r17 = r16
			else
				r17 = 0
			end
			if r10 then
				r16 = (r15 * r5)
				r18 = r16
			else
				r18 = 0
			end
			r16 = (r14 + r9)
			if r10 then
				r10 = (r15 * r4)
				r11 = r10
			end
			if r12 then
				r10 = (r13 * r8)
				r15 = r10
			else
				r15 = 0
			end
			r10 = r15
			if r12 then
				r14 = (r13 * r6)
				r9 = r14
			else
				r9 = 0
			end
			r14 = r9
			if r12 then
				r12 = (r13 * r2)
				r13 = r12
			else
				r13 = 0
			end
			r12 = r13
			r19 = (1.0 / r3)
			r3 = (r1 * r19)
			r19 = (r3 >= 0)
			r1 = (r19 and 1.0 or 0.0)
			r19 = A.EmtMat2Attr[1]
			r20 = A.LocalDiffAttr[1]
			r21 = A.LocalDiffAttr[2]
			r22 = A.LocalDiffAttr[3]
			r23 = A.EmtMat1Attr[1]
			r24 = A.EmtMat0Attr[1]
			r25 = fma(r1, (-1), 1)
			r26 = fma(r1, (-1), 1)
			r27 = (r20 * r19)
			r28 = (r20 * r23)
			r29 = fma(r8, r21, r27)
			r27 = (r20 * r24)
			r20 = fma(r6, r21, r28)
			r28 = fma(r7, r22, r29)
			r29 = fma(r2, r21, r27)
			r27 = fma(r5, r22, r20)
			r20 = (0.0 + r28)
			r28 = fma(r4, r22, r29)
			r22 = (0.0 + r27)
			r27 = (r20 + 9.99999997E-07)
			r20 = (0.0 + r28)
			r28 = (r3 >= 1)
			r29 = (r28 and 1.0 or 0.0)
			r28 = (r22 * r15)
			r21 = (r3 + 0)
			r3 = (r27 * r9)
			r30 = (r3 == r28)
			r28 = (r20 * r20)
			r3 = fma(r22, r22, r28)
			r28 = fma(r27, r27, r3)
			if r30 then
				r3 = fma(r17, 0.0010000000474974513, r15)
				r10 = r3
			end
			r3 = rsq(r28)
			r28 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r17 = A.LocalPosAttr[3]
			if r30 then
				r31 = fma(r11, 0.0010000000474974513, r13)
				r12 = r31
			end
			if r30 then
				r30 = fma(r18, 0.0010000000474974513, r9)
				r14 = r30
			end
			K[21] = (r27 * r3)
			K[15] = (r20 * r3)
			K[8] = (r22 * r3)
			r3 = A.ScaleAttr[2]
			r22 = (0.0 - r12)
			r20 = (K[21] * r22)
			r22 = (0.0 - r10)
			r27 = (K[8] * r22)
			r22 = fma(r1, (-1), 1)
			r30 = (0.0 - r29)
			r9 = fma(r1, r30, r1)
			r30 = (0.0 - r10)
			r10 = (0.0 - r20)
			r20 = fma(K[15], r30, r10)
			r10 = fma(r21, 0.5, 1)
			r30 = (0.0 - r14)
			r1 = (0.0 - r27)
			r27 = fma(K[21], r30, r1)
			r30 = (r24 * r28)
			r24 = fma(r10, r9, r26)
			r10 = fma(r21, 0, 1)
			r26 = (0.0 - r14)
			r14 = (K[15] * r26)
			r26 = A.ScaleAttr[3]
			r1 = (r27 * r27)
			r18 = fma(r21, 0, 1)
			r21 = (r19 * r28)
			r19 = fma(r29, 1.5, r24)
			r24 = fma(r10, r9, r25)
			r25 = (0.0 - r12)
			r12 = (0.0 - r14)
			r14 = fma(K[8], r25, r12)
			r12 = fma(r20, r20, r1)
			r1 = fma(r18, r9, r22)
			r22 = A.EmtMat0Attr[4]
			r9 = (r23 * r28)
			r28 = (r19 * r3)
			r3 = fma(r29, 1, r24)
			r24 = fma(r8, r15, r21)
			r8 = fma(r14, r14, r12)
			r12 = fma(r29, 1, r1)
			r1 = A.EmtMat1Attr[4]
			r29 = fma(r6, r15, r9)
			r6 = rsq(r8)
			K[7] = (r28 * D[3][3])
			r28 = A.EmtMat2Attr[4]
			r8 = (r16 * r3)
			r16 = fma(r2, r15, r30)
			r30 = fma(r5, r17, r29)
			r5 = fma(r7, r17, r24)
			r24 = (r12 * r26)
			K[11] = (r8 * D[3][2])
			r8 = fma(r4, r17, r16)
			K[9] = (r14 * r6)
			K[19] = (r27 * r6)
			K[17] = (r24 * D[3][4])
			K[13] = (r20 * r6)
			r6 = (K[8] * K[9])
			r20 = (K[21] * K[19])
			r24 = (0.0 - r6)
			K[18] = fma(K[21], K[13], r24)
			r24 = (K[15] * K[13])
			K[14] = (r8 + r22)
			r22 = (0.0 - r20)
			K[16] = fma(K[15], K[9], r22)
			r22 = (0.0 - r24)
			K[12] = fma(K[8], K[19], r22)
			K[10] = (r30 + r1)
			K[20] = (r5 + r28)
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
			r6 = (K[7] * r5)
			r5 = (K[11] * r8)
			r8 = (r6 * K[15])
			r9 = (r6 * K[21])
			r10 = (K[17] * r7)
			r7 = (r6 * K[8])
			r6 = fma(r5, K[19], r8)
			r8 = fma(r5, K[13], r7)
			r7 = fma(r5, K[9], r9)
			r9 = fma(r10, K[18], r6)
			r6 = fma(r10, K[16], r8)
			r8 = (K[14] + r9)
			r9 = fma(r10, K[12], r7)
			r7 = (K[10] + r6)
			r6 = (0.0 + r8)
			r8 = (K[20] + r9)
			r9 = (0.0 + r7)
			r7 = (r6 * W[11][1])
			r10 = (r6 * W[10][1])
			r5 = (r6 * W[9][1])
			r11 = (r6 * W[8][1])
			r6 = (0.0 + r8)
			r8 = fma(r9, W[11][2], r7)
			r7 = fma(r9, W[10][2], r10)
			r10 = fma(r9, W[9][2], r5)
			r5 = fma(r9, W[8][2], r11)
			r11 = fma(r6, W[11][3], r8)
			r8 = fma(r6, W[10][3], r7)
			r7 = fma(r6, W[9][3], r10)
			r10 = fma(r6, W[8][3], r5)
			r5 = (r11 + W[11][4])
			r11 = (r8 + W[10][4])
			r8 = (r7 + W[9][4])
			r7 = (r10 + W[8][4])
			r3 = r7
			r4 = r8
			r1 = r11
			r2 = r5
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

