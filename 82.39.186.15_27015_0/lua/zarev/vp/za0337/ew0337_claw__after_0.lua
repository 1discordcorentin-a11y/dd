-- oink.industries
-- lua source: lua/zarev/vp/za0337/ew0337_claw__after_0.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			r4 = A.EmtMat0Attr[2]
			r2 = A.EmtMat0Attr[3]
			r5 = A.EmtMat1Attr[2]
			r6 = A.EmtMat1Attr[3]
			r7 = A.EmtMat2Attr[2]
			r8 = A.EmtMat2Attr[3]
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
			r12 = A.ScaleAttr[1]
			r15 = (r9 > 0.0)
			r9 = r12
			if r10 then
				r16 = rsq(r11)
				r11 = r16
			else
				r11 = 0
			end
			r16 = r11
			if r15 then
				r17 = rsq(r13)
				r13 = r17
			else
				r13 = 0
			end
			r17 = r13
			if (not r15) then
				r17 = 0
			end
			r13 = (r14 + r12)
			r12 = r17
			if (not r15) then
				r9 = 0
			end
			r14 = r9
			if r10 then
				r9 = (r11 * r7)
				r18 = r9
			else
				r18 = 0
			end
			r9 = r18
			if r10 then
				r19 = (r11 * r5)
				r20 = r19
			else
				r20 = 0
			end
			r19 = r20
			if r10 then
				r10 = (r11 * r4)
				r11 = r10
			else
				r11 = 0
			end
			r10 = r11
			if (not r15) then
				r16 = 0
			end
			r21 = r16
			if r15 then
				r16 = (r17 * r8)
				r21 = r16
			end
			if r15 then
				r16 = (r17 * r6)
				r14 = r16
			end
			if r15 then
				r15 = (r17 * r2)
				r12 = r15
			end
			r15 = (1.0 / r3)
			r3 = (r1 * r15)
			r15 = A.EmtMat2Attr[1]
			r1 = A.LocalDiffAttr[1]
			r17 = A.LocalDiffAttr[2]
			r16 = A.LocalDiffAttr[3]
			r22 = A.EmtMat1Attr[1]
			r23 = A.EmtMat0Attr[1]
			r24 = (r3 >= 0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = (r3 + 0)
			r26 = fma(r25, (-1), 1)
			r27 = fma(r25, (-1), 1)
			r28 = fma(r25, (-1), 1)
			r29 = (r1 * r15)
			r30 = (r1 * r22)
			r31 = fma(r7, r17, r29)
			r29 = (r1 * r23)
			r1 = fma(r5, r17, r30)
			r30 = fma(r8, r16, r31)
			r31 = fma(r4, r17, r29)
			r17 = fma(r6, r16, r1)
			r1 = (0.0 + r30)
			r30 = fma(r2, r16, r31)
			r16 = (0.0 + r17)
			r17 = (r1 + 9.99999997E-07)
			r1 = (0.0 + r30)
			r30 = (r16 * r18)
			r31 = (r17 * r20)
			r29 = (r1 * r1)
			r32 = (r31 == r30)
			r30 = fma(r16, r16, r29)
			r29 = fma(r17, r17, r30)
			r30 = rsq(r29)
			r29 = A.ScaleAttr[2]
			if r32 then
				r31 = fma(r21, 0.0010000000474974513, r18)
				r9 = r31
			end
			if r32 then
				r31 = fma(r12, 0.0010000000474974513, r11)
				r10 = r31
			end
			if r32 then
				r32 = fma(r14, 0.0010000000474974513, r20)
				r19 = r32
			end
			r32 = (r3 >= 1)
			r3 = (r32 and 1.0 or 0.0)
			r32 = A.LocalPosAttr[1]
			r20 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			K[9] = (r16 * r30)
			K[7] = (r17 * r30)
			K[12] = (r1 * r30)
			r1 = (0.0 - r3)
			r30 = fma(r25, r1, r25)
			r1 = (0.0 - r9)
			r25 = (K[9] * r1)
			r1 = fma(r24, 0.48000001907348633, 1)
			r17 = fma(r24, 0.48000001907348633, 1)
			r16 = (0.0 - r10)
			r31 = (K[7] * r16)
			r16 = fma(r24, 0.48000001907348633, 1)
			r24 = A.ScaleAttr[3]
			r12 = (0.0 - r19)
			r11 = (0.0 - r25)
			r25 = fma(K[7], r12, r11)
			r12 = (0.0 - r19)
			r19 = (K[12] * r12)
			r12 = fma(r1, r30, r27)
			r1 = (0.0 - r9)
			r9 = (0.0 - r31)
			r31 = fma(K[12], r1, r9)
			r9 = fma(r17, r30, r26)
			r26 = fma(r16, r30, r28)
			r28 = (r25 * r25)
			r30 = (0.0 - r10)
			r10 = (0.0 - r19)
			r19 = fma(K[9], r30, r10)
			r10 = fma(r3, 1.4800000190734863, r12)
			r12 = fma(r3, 1.4800000190734863, r9)
			r9 = fma(r3, 1.4800000190734863, r26)
			r26 = fma(r31, r31, r28)
			r28 = (r15 * r32)
			r15 = (r10 * r29)
			r10 = A.EmtMat0Attr[4]
			r29 = (r22 * r32)
			r22 = (r13 * r12)
			r12 = fma(r19, r19, r26)
			r26 = rsq(r12)
			K[8] = (r15 * D[3][3])
			r15 = (r9 * r24)
			r9 = (r23 * r32)
			r23 = A.EmtMat1Attr[4]
			r32 = fma(r5, r20, r29)
			K[18] = (r22 * D[3][2])
			r22 = fma(r7, r20, r28)
			K[16] = (r15 * D[3][4])
			r15 = fma(r4, r20, r9)
			r9 = fma(r6, r14, r32)
			r6 = A.EmtMat2Attr[4]
			r32 = fma(r8, r14, r22)
			K[19] = (r19 * r26)
			K[20] = (r25 * r26)
			K[21] = (r31 * r26)
			r31 = (K[9] * K[19])
			r26 = fma(r2, r14, r15)
			r15 = (K[7] * K[20])
			r2 = (0.0 - r31)
			K[10] = fma(K[7], K[21], r2)
			r2 = (K[12] * K[21])
			K[13] = (r26 + r10)
			r10 = (0.0 - r15)
			K[15] = fma(K[12], K[19], r10)
			K[11] = (r9 + r23)
			r9 = (0.0 - r2)
			K[14] = fma(K[9], K[20], r9)
			K[17] = (r32 + r6)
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
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[8] * r8)
			r8 = (K[18] * r6)
			r6 = (r5 * K[12])
			r9 = (K[16] * r7)
			r7 = (r5 * K[9])
			r10 = fma(r8, K[20], r6)
			r6 = fma(r8, K[21], r7)
			r7 = (r5 * K[7])
			r5 = fma(r9, K[10], r10)
			r10 = fma(r8, K[19], r7)
			r8 = fma(r9, K[15], r6)
			r6 = (K[13] + r5)
			r5 = fma(r9, K[14], r10)
			r9 = (K[11] + r8)
			r8 = (0.0 + r6)
			r6 = (K[17] + r5)
			r5 = (0.0 + r9)
			r9 = (r8 * W[11][1])
			r10 = (r8 * W[10][1])
			r7 = (r8 * W[9][1])
			r11 = (r8 * W[8][1])
			r8 = (0.0 + r6)
			r6 = fma(r5, W[11][2], r9)
			r9 = fma(r5, W[10][2], r10)
			r10 = fma(r5, W[9][2], r7)
			r7 = fma(r5, W[8][2], r11)
			r11 = fma(r8, W[11][3], r6)
			r6 = fma(r8, W[10][3], r9)
			r9 = fma(r8, W[9][3], r10)
			r10 = fma(r8, W[8][3], r7)
			r7 = (r11 + W[11][4])
			r11 = (r6 + W[10][4])
			r6 = (r9 + W[9][4])
			r9 = (r10 + W[8][4])
			r4 = r9
			r3 = r6
			r1 = r11
			r2 = r7
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

